//+------------------------------------------------------------------+
//|                         PositionHandler.mqh                      |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef POSITION_HANDLER_MQH
#define POSITION_HANDLER_MQH

#include <Trade\Trade.mqh>
#include "PositionTracker.mqh"
#include "../Core/InputManager.mqh" // _Digits 사용 등

//+------------------------------------------------------------------+
//| 포지션 트리거 처리 함수                                          |
//+------------------------------------------------------------------+
void HandlePositionTriggers()
{
   if(ArraySize(managedStates) == 0) return;
   
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      static datetime lastWarningTime = 0;
      datetime currentTime = TimeCurrent();
      
      // 경고를 1분에 한 번만 표시
      if(currentTime - lastWarningTime > 60)
      {
         Print("경고: 자동 거래가 비활성화되어 있습니다. 메타트레이더에서 '자동 거래 허용' 버튼을 활성화하세요.");
         lastWarningTime = currentTime;
      }
      return; 
   }
   
   MqlTick tick;
   CTrade tradeHandler; // 이름 변경 (positionTrade -> tradeHandler)
   tradeHandler.SetDeviationInPoints(10); 
   
   for(int i=ArraySize(managedStates)-1; i>=0; i--)
   {
      if (managedStates[i].is_pending_order)
      {
         if (!OrderSelect(managedStates[i].original_input_ticket))
         {
            continue;
         }
         double orderSL = OrderGetDouble(ORDER_SL);
         double orderTP = OrderGetDouble(ORDER_TP);
         double targetSL_gui = managedStates[i].sl_price;
         double targetTP_gui = managedStates[i].tp3_price;
         bool modifyOrderNeeded = false;
         double point = SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT);
         int digits = (int)SymbolInfoInteger(managedStates[i].symbol, SYMBOL_DIGITS);

         if (targetSL_gui > 0 && MathAbs(orderSL - targetSL_gui) > point * 0.1) modifyOrderNeeded = true;
         else if (targetSL_gui == 0 && orderSL > 0) modifyOrderNeeded = true;
         if (targetTP_gui > 0 && MathAbs(orderTP - targetTP_gui) > point * 0.1) modifyOrderNeeded = true;
         else if (targetTP_gui == 0 && orderTP > 0) modifyOrderNeeded = true;

         if (modifyOrderNeeded)
         {
            double priceOpen = OrderGetDouble(ORDER_PRICE_OPEN);
            ENUM_ORDER_TYPE_TIME time_in_force = (ENUM_ORDER_TYPE_TIME)OrderGetInteger(ORDER_TYPE_TIME);
            
            double final_orderSL = 0.0;
            double final_orderTP = 0.0;

            if (managedStates[i].sl_is_limit && managedStates[i].sl_price > 0)
            {
               final_orderSL = managedStates[i].sl_price;
            }
            if (managedStates[i].tp3_is_limit && managedStates[i].tp3_price > 0)
            {
               final_orderTP = managedStates[i].tp3_price;
            }

            if (tradeHandler.OrderModify(managedStates[i].original_input_ticket,
                                       priceOpen,
                                       final_orderSL > 0 ? NormalizeDouble(final_orderSL, digits) : 0.0,
                                       final_orderTP > 0 ? NormalizeDouble(final_orderTP, digits) : 0.0,
                                       time_in_force,
                                       (datetime)OrderGetInteger(ORDER_TIME_EXPIRATION),
                                       OrderGetDouble(ORDER_PRICE_STOPLIMIT)))
            {
               PrintMessage(StringFormat("지정가 주문 #%d: TP/SL 수정 완료 (Order TP: %s, Order SL: %s). TP3 Mode: %s, SL Mode: %s",
                              managedStates[i].original_input_ticket,
                              final_orderTP > 0 ? DoubleToString(final_orderTP, digits) : "미설정(BID모드 또는 0)",
                              final_orderSL > 0 ? DoubleToString(final_orderSL, digits) : "미설정(BID모드 또는 0)",
                              managedStates[i].tp3_is_limit ? "LIMIT" : "BID",
                              managedStates[i].sl_is_limit ? "LIMIT" : "BID"
                              ));
            }
            else
            {
               PrintMessage(StringFormat("지정가 주문 #%d: TP/SL 수정 실패. 에러: %d, %s",
                              managedStates[i].original_input_ticket, tradeHandler.ResultRetcode(), tradeHandler.ResultRetcodeDescription()));
            }
         }
      }
      else // 오픈 포지션 처리
      {
         if(managedStates[i].ticket == 0) continue;

         if(!PositionSelectByTicket(managedStates[i].ticket))
         {
            PrintMessage(StringFormat("포지션 #%d 이(가) 더 이상 존재하지 않습니다. 관리 목록에서 제거합니다 (HandlePositionTriggers).", managedStates[i].ticket));
            RemovePositionFromManaged(i);
            continue;
         }

        // =========================================================================================
        // ▼▼▼ [최종 제안 코드] 네이티브(수동) TP/SL 변경 감지 및 EA 상태 양방향 동기화 로직 ▼▼▼
        // =========================================================================================
        double nativeSL = PositionGetDouble(POSITION_SL);
        double nativeTP = PositionGetDouble(POSITION_TP);
        double point = SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT);
        bool isSyncNeeded = false;

        // --- 1. SL 동기화 체크 ---
        // CASE A: 사용자가 수동으로 SL을 설정/변경했고, 그 값이 EA의 LIMIT 설정과 다를 때
        if (nativeSL > 0 && (!managedStates[i].sl_is_limit || MathAbs(nativeSL - managedStates[i].sl_price) > point))
        {
            PrintMessage(StringFormat("포지션 #%d: 수동 SL 설정/변경 감지. EA를 LIMIT 모드로 전환하고 가격(%s)을 동기화합니다.", managedStates[i].ticket, DoubleToString(nativeSL)));
            managedStates[i].sl_is_limit = true;
            managedStates[i].sl_price = nativeSL;
            isSyncNeeded = true;
        }
        // CASE B: 사용자가 수동으로 SL을 제거했고, EA는 LIMIT 모드로 알고 있을 때
        else if (nativeSL == 0 && managedStates[i].sl_is_limit && managedStates[i].sl_price > 0)
        {
            PrintMessage(StringFormat("포지션 #%d: 수동 SL 제거 감지. EA를 BID 모드로 전환하고 SL 가격을 0으로 동기화합니다.", managedStates[i].ticket));
            managedStates[i].sl_is_limit = false;
            managedStates[i].sl_price = 0;
            isSyncNeeded = true;
        }

        // --- 2. TP 동기화 체크 ---
        // CASE A: 사용자가 수동으로 TP를 설정/변경했고, 그 값이 EA의 LIMIT 설정과 다를 때
        if (nativeTP > 0 && (!managedStates[i].tp3_is_limit || MathAbs(nativeTP - managedStates[i].tp3_price) > point))
        {
            PrintMessage(StringFormat("포지션 #%d: 수동 TP 설정/변경 감지. EA를 LIMIT 모드로 전환하고 가격(%s)을 동기화합니다.", managedStates[i].ticket, DoubleToString(nativeTP)));
            managedStates[i].tp3_is_limit = true;
            managedStates[i].tp3_price = nativeTP;
            isSyncNeeded = true;
        }
        // CASE B: 사용자가 수동으로 TP를 제거했고, EA는 LIMIT 모드로 알고 있을 때
        else if (nativeTP == 0 && managedStates[i].tp3_is_limit && managedStates[i].tp3_price > 0)
        {
            PrintMessage(StringFormat("포지션 #%d: 수동 TP 제거 감지. EA를 BID 모드로 전환하고 TP3 가격을 0으로 동기화합니다.", managedStates[i].ticket));
            managedStates[i].tp3_is_limit = false;
            managedStates[i].tp3_price = 0;
            isSyncNeeded = true;
        }

        // --- 3. 동기화가 필요하면 실제 데이터(g_변수, GUI, 파일) 업데이트 ---
        if (isSyncNeeded)
        {
            // g_ 변수 업데이트 (GUI와 파일 저장을 위해)
            for(int j = 1; j <= MAX_TICKETS_INPUT; j++)
            {
               if(g_tickets[j] == managedStates[i].original_input_ticket)
               {
                  g_sl_is_limit[j] = managedStates[i].sl_is_limit;
                  g_sl_prices[j] = managedStates[i].sl_price;
                  g_tp3_is_limit[j] = managedStates[i].tp3_is_limit;
                  g_tp3_prices[j] = managedStates[i].tp3_price;
                  break;
               }
            }

            SaveSettings(); // 변경사항을 파일에 즉시 저장

            // GUI 패널 즉시 새로고침
            if(InpShowPanel && CheckPointer(GUIManager.GetTradePanel()) != POINTER_INVALID)
            {
               CPanelDataManager* dataManager = GUIManager.GetTradePanel().GetDataManager();
               if(CheckPointer(dataManager) != POINTER_INVALID)
               {
                  dataManager.LoadPanelData(); // g_변수 -> GUI
               }
            }
            
            // 동기화 후에는 이번 틱의 로직을 건너뛰고, 다음 틱에서 새로운 상태로 다시 시작
            continue; 
        }
        // =========================================================================================
        // ▲▲▲ [최종 제안 코드] 동기화 로직 끝 ▲▲▲
        // =========================================================================================

         if(!SymbolInfoTick(managedStates[i].symbol, tick))
         {
             PrintMessage(StringFormat("심볼 %s 의 가격 정보를 가져올 수 없습니다 (HandlePositionTriggers)", managedStates[i].symbol));
             continue;
         }

         ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)managedStates[i].position_type_value;
         double currentPrice = (posType == POSITION_TYPE_BUY) ? tick.bid : tick.ask;
         double currentVolume = PositionGetDouble(POSITION_VOLUME);
         int digits = (int)SymbolInfoInteger(managedStates[i].symbol, SYMBOL_DIGITS);

         // --- 매수 포지션 처리 ---
         if(posType == POSITION_TYPE_BUY)
         {
            // SL 트리거 (BID 모드)
            if(!managedStates[i].sl_triggered && managedStates[i].sl_price > 0 && 
               !managedStates[i].sl_is_limit && currentPrice <= managedStates[i].sl_price)
            {
               PrintMessage(StringFormat("SL 트리거 (BID): 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               if(tradeHandler.PositionClose(managedStates[i].ticket))
               {
                  managedStates[i].sl_triggered = true;
                  PrintMessage(StringFormat("포지션 #%d SL 청산 완료", managedStates[i].ticket));
               }
               else
               {
                  uint errorCode = tradeHandler.ResultRetcode();
                  Print("포지션 #", managedStates[i].ticket, " SL 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                  
                  if(errorCode == 10027) // AUTO_TRADING_DISABLED
                  {
                     managedStates[i].sl_triggered = true;
                     Print("자동 거래가 비활성화되어 있어 SL 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                  }
               }
               continue; 
            }
            
            // TP3 트리거 (BID 모드)
            if(!managedStates[i].tp3_triggered && managedStates[i].tp3_price > 0 && 
               !managedStates[i].tp3_is_limit && currentPrice >= managedStates[i].tp3_price)
            {
               PrintMessage(StringFormat("TP3 트리거 (BID): 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               if(tradeHandler.PositionClose(managedStates[i].ticket))
               {
                  managedStates[i].tp3_triggered = true;
                  PrintMessage(StringFormat("포지션 #%d TP3 청산 완료", managedStates[i].ticket));
               }
               else
               {
                  uint errorCode = tradeHandler.ResultRetcode();
                  Print("포지션 #", managedStates[i].ticket, " TP3 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                  
                  if(errorCode == 10027) // AUTO_TRADING_DISABLED
                  {
                     managedStates[i].tp3_triggered = true;
                     Print("자동 거래가 비활성화되어 있어 TP3 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                  }
               }
               continue; 
            }
            
            // SL LIMIT 모드 (포지션 SL 설정)
            if(!managedStates[i].sl_triggered && managedStates[i].sl_price > 0 && managedStates[i].sl_is_limit)
            {
               double currentSL = PositionGetDouble(POSITION_SL);
               if(MathAbs(currentSL - managedStates[i].sl_price) > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT) * 0.1 )
               {
                  if(tradeHandler.PositionModify(managedStates[i].ticket, managedStates[i].sl_price, PositionGetDouble(POSITION_TP)))
                  {
                     PrintMessage(StringFormat("포지션 #%d SL LIMIT 설정/수정 완료: %s", managedStates[i].ticket, DoubleToString(managedStates[i].sl_price, digits)));
                  } else {
                     PrintMessage(StringFormat("포지션 #%d SL LIMIT 설정/수정 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                  }
               }
            }
            // SL BID 모드일 때 불필요한 SL 제거 (추가)
            else if (!managedStates[i].sl_is_limit && PositionGetDouble(POSITION_SL) > 0)
            {
                if(tradeHandler.PositionModify(managedStates[i].ticket, 0.0, PositionGetDouble(POSITION_TP)))
                {
                    PrintMessage(StringFormat("포지션 #%d SL BID 모드: 기존 SL 제거 완료", managedStates[i].ticket));
                } else {
                    PrintMessage(StringFormat("포지션 #%d SL BID 모드: 기존 SL 제거 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                }
            }

            // TP3 LIMIT 모드 (포지션 TP 설정)
            if(!managedStates[i].tp3_triggered && managedStates[i].tp3_price > 0 && managedStates[i].tp3_is_limit)
            {
               double currentTP = PositionGetDouble(POSITION_TP);
               if(MathAbs(currentTP - managedStates[i].tp3_price) > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT) * 0.1 )
               {
                  if(tradeHandler.PositionModify(managedStates[i].ticket, PositionGetDouble(POSITION_SL), managedStates[i].tp3_price))
                  {
                     PrintMessage(StringFormat("포지션 #%d TP3 LIMIT 설정/수정 완료: %s", managedStates[i].ticket, DoubleToString(managedStates[i].tp3_price, digits)));
                  } else {
                     PrintMessage(StringFormat("포지션 #%d TP3 LIMIT 설정/수정 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                  }
               }
            }
            // TP3 BID 모드일 때 불필요한 TP 제거 (추가)
             else if (!managedStates[i].tp3_is_limit && PositionGetDouble(POSITION_TP) > 0)
            {
                if(tradeHandler.PositionModify(managedStates[i].ticket, PositionGetDouble(POSITION_SL), 0.0))
                {
                    PrintMessage(StringFormat("포지션 #%d TP3 BID 모드: 기존 TP 제거 완료", managedStates[i].ticket));
                } else {
                    PrintMessage(StringFormat("포지션 #%d TP3 BID 모드: 기존 TP 제거 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                }
            }

            // TP2 트리거 (부분 청산)
            if(!managedStates[i].tp2_triggered && 
               managedStates[i].tp2_price > 0 && managedStates[i].tp2_lots > 0 && 
               currentPrice >= managedStates[i].tp2_price)
            {
               PrintMessage(StringFormat("TP2 트리거: 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               double closeVolume = MathMin(managedStates[i].tp2_lots, currentVolume);
               if(closeVolume > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_MIN) - SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_STEP)/2.0 )
               {
                  if(tradeHandler.PositionClosePartial(managedStates[i].ticket, closeVolume))
                  {
                     managedStates[i].tp2_triggered = true;
                     PrintMessage(StringFormat("포지션 #%d TP2 부분 청산 완료, 랏: %.2f", managedStates[i].ticket, closeVolume));
                  }
                  else
                  {
                     uint errorCode = tradeHandler.ResultRetcode();
                     Print("포지션 #", managedStates[i].ticket, " TP2 부분 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                     
                     if(errorCode == 10027) // AUTO_TRADING_DISABLED
                     {
                        managedStates[i].tp2_triggered = true;
                        Print("자동 거래가 비활성화되어 있어 TP2 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                     }
                  }
               }
            }
            
            // TP1 트리거 (부분 청산)
            if(!managedStates[i].tp1_triggered && 
               managedStates[i].tp1_price > 0 && managedStates[i].tp1_lots > 0 && 
               currentPrice >= managedStates[i].tp1_price)
            {
               PrintMessage(StringFormat("TP1 트리거: 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               double closeVolume = MathMin(managedStates[i].tp1_lots, currentVolume);
               if(closeVolume > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_MIN) - SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_STEP)/2.0 )
               {
                  if(tradeHandler.PositionClosePartial(managedStates[i].ticket, closeVolume))
                  {
                     managedStates[i].tp1_triggered = true;
                     PrintMessage(StringFormat("포지션 #%d TP1 부분 청산 완료, 랏: %.2f", managedStates[i].ticket, closeVolume));
                  }
                  else
                  {
                     uint errorCode = tradeHandler.ResultRetcode();
                     Print("포지션 #", managedStates[i].ticket, " TP1 부분 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                     
                     if(errorCode == 10027) // AUTO_TRADING_DISABLED
                     {
                        managedStates[i].tp1_triggered = true;
                        Print("자동 거래가 비활성화되어 있어 TP1 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                     }
                  }
               }
            }
         }
         // --- 매도 포지션 처리 ---
         else if(posType == POSITION_TYPE_SELL)
         {
            // SL 트리거 (BID 모드) - 매도는 ASK 가격이 SL 도달
            if(!managedStates[i].sl_triggered && managedStates[i].sl_price > 0 &&
               !managedStates[i].sl_is_limit && currentPrice >= managedStates[i].sl_price)
            {
               PrintMessage(StringFormat("SL 트리거 (BID): 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               if(tradeHandler.PositionClose(managedStates[i].ticket))
               {
                  managedStates[i].sl_triggered = true;
                  PrintMessage(StringFormat("포지션 #%d SL 청산 완료", managedStates[i].ticket));
               }
               else
               {
                  uint errorCode = tradeHandler.ResultRetcode();
                  Print("포지션 #", managedStates[i].ticket, " SL 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                  
                  if(errorCode == 10027) // AUTO_TRADING_DISABLED
                  {
                     managedStates[i].sl_triggered = true;
                     Print("자동 거래가 비활성화되어 있어 SL 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                  }
               }
               continue;
            }
            
            // TP3 트리거 (BID 모드) - 매도는 ASK 가격이 TP 도달
            if(!managedStates[i].tp3_triggered && managedStates[i].tp3_price > 0 &&
               !managedStates[i].tp3_is_limit && currentPrice <= managedStates[i].tp3_price)
            {
               PrintMessage(StringFormat("TP3 트리거 (BID): 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               if(tradeHandler.PositionClose(managedStates[i].ticket))
               {
                  managedStates[i].tp3_triggered = true;
                  PrintMessage(StringFormat("포지션 #%d TP3 청산 완료", managedStates[i].ticket));
               }
               else
               {
                  uint errorCode = tradeHandler.ResultRetcode();
                  Print("포지션 #", managedStates[i].ticket, " TP3 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                  
                  if(errorCode == 10027) // AUTO_TRADING_DISABLED
                  {
                     managedStates[i].tp3_triggered = true;
                     Print("자동 거래가 비활성화되어 있어 TP3 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                  }
               }
               continue;
            }

            // SL LIMIT 모드 (포지션 SL 설정)
            if(!managedStates[i].sl_triggered && managedStates[i].sl_price > 0 && managedStates[i].sl_is_limit)
            {
               double currentSL = PositionGetDouble(POSITION_SL);
               if(MathAbs(currentSL - managedStates[i].sl_price) > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT) * 0.1 )
               {
                  if(tradeHandler.PositionModify(managedStates[i].ticket, managedStates[i].sl_price, PositionGetDouble(POSITION_TP)))
                  {
                     PrintMessage(StringFormat("포지션 #%d SL LIMIT 설정/수정 완료: %s", managedStates[i].ticket, DoubleToString(managedStates[i].sl_price, digits)));
                  } else {
                      PrintMessage(StringFormat("포지션 #%d SL LIMIT 설정/수정 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                  }
               }
            }
             // SL BID 모드일 때 불필요한 SL 제거 (추가)
            else if (!managedStates[i].sl_is_limit && PositionGetDouble(POSITION_SL) > 0)
            {
                if(tradeHandler.PositionModify(managedStates[i].ticket, 0.0, PositionGetDouble(POSITION_TP)))
                {
                    PrintMessage(StringFormat("포지션 #%d SL BID 모드: 기존 SL 제거 완료", managedStates[i].ticket));
                } else {
                    PrintMessage(StringFormat("포지션 #%d SL BID 모드: 기존 SL 제거 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                }
            }

            // TP3 LIMIT 모드 (포지션 TP 설정)
            if(!managedStates[i].tp3_triggered && managedStates[i].tp3_price > 0 && managedStates[i].tp3_is_limit)
            {
               double currentTP = PositionGetDouble(POSITION_TP);
               if(MathAbs(currentTP - managedStates[i].tp3_price) > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT) * 0.1 )
               {
                  if(tradeHandler.PositionModify(managedStates[i].ticket, PositionGetDouble(POSITION_SL), managedStates[i].tp3_price))
                  {
                     PrintMessage(StringFormat("포지션 #%d TP3 LIMIT 설정/수정 완료: %s", managedStates[i].ticket, DoubleToString(managedStates[i].tp3_price, digits)));
                  } else {
                     PrintMessage(StringFormat("포지션 #%d TP3 LIMIT 설정/수정 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                  }
               }
            }
            // TP3 BID 모드일 때 불필요한 TP 제거 (추가)
             else if (!managedStates[i].tp3_is_limit && PositionGetDouble(POSITION_TP) > 0)
            {
                if(tradeHandler.PositionModify(managedStates[i].ticket, PositionGetDouble(POSITION_SL), 0.0))
                {
                    PrintMessage(StringFormat("포지션 #%d TP3 BID 모드: 기존 TP 제거 완료", managedStates[i].ticket));
                } else {
                    PrintMessage(StringFormat("포지션 #%d TP3 BID 모드: 기존 TP 제거 실패. 에러: %d", managedStates[i].ticket, tradeHandler.ResultRetcode()));
                }
            }

            // TP2 트리거 (부분 청산) - 매도는 ASK 가격이 TP2 도달
            if(!managedStates[i].tp2_triggered && 
               managedStates[i].tp2_price > 0 && managedStates[i].tp2_lots > 0 && 
               currentPrice <= managedStates[i].tp2_price)
            {
               PrintMessage(StringFormat("TP2 트리거: 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               double closeVolume = MathMin(managedStates[i].tp2_lots, currentVolume);
               if(closeVolume > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_MIN) - SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_STEP)/2.0 )
               {
                  if(tradeHandler.PositionClosePartial(managedStates[i].ticket, closeVolume))
                  {
                     managedStates[i].tp2_triggered = true;
                     PrintMessage(StringFormat("포지션 #%d TP2 부분 청산 완료, 랏: %.2f", managedStates[i].ticket, closeVolume));
                  }
                  else
                  {
                     uint errorCode = tradeHandler.ResultRetcode();
                     Print("포지션 #", managedStates[i].ticket, " TP2 부분 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                     
                     if(errorCode == 10027) // AUTO_TRADING_DISABLED
                     {
                        managedStates[i].tp2_triggered = true;
                        Print("자동 거래가 비활성화되어 있어 TP2 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                     }
                  }
               }
            }
            
            // TP1 트리거 (부분 청산) - 매도는 ASK 가격이 TP1 도달
            if(!managedStates[i].tp1_triggered && 
               managedStates[i].tp1_price > 0 && managedStates[i].tp1_lots > 0 && 
               currentPrice <= managedStates[i].tp1_price)
            {
               PrintMessage(StringFormat("TP1 트리거: 포지션 #%d, 가격: %s", managedStates[i].ticket, DoubleToString(currentPrice, digits)));
               double closeVolume = MathMin(managedStates[i].tp1_lots, currentVolume);
               if(closeVolume > SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_MIN) - SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_STEP)/2.0 )
               {
                  if(tradeHandler.PositionClosePartial(managedStates[i].ticket, closeVolume))
                  {
                     managedStates[i].tp1_triggered = true;
                     PrintMessage(StringFormat("포지션 #%d TP1 부분 청산 완료, 랏: %.2f", managedStates[i].ticket, closeVolume));
                  }
                  else
                  {
                     uint errorCode = tradeHandler.ResultRetcode();
                     Print("포지션 #", managedStates[i].ticket, " TP1 부분 청산 실패. 에러: ", errorCode, ", ", tradeHandler.ResultRetcodeDescription());
                     
                     if(errorCode == 10027) // AUTO_TRADING_DISABLED
                     {
                        managedStates[i].tp1_triggered = true;
                        Print("자동 거래가 비활성화되어 있어 TP1 청산을 중단합니다. 수동으로 포지션을 관리하세요.");
                     }
                  }
               }
            }
         }
      }
   }
}

#endif