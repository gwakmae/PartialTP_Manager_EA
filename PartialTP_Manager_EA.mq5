//+------------------------------------------------------------------+
//|                                     PartialTP_Manager_EA.mq5     |
//|                        Copyright 2023, Your Name/Company         |
//|                                       https://www.example.com    |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Your Name/Company"
#property link      "https://www.example.com"
#property version   "1.09" // 버전 업데이트 (오픈 포지션 패널 추가)
#property description "개별 티켓 입력 기반 다단계 부분/전체 익절(가격/랏) 및 SL(가격) 관리 EA - OnTick/OnTimer 선택 가능 + 오픈 포지션 목록 표시"

// 버전 상수 정의 (오류 수정)
#define EA_VERSION "1.09"

// 코어 모듈 포함
#include "Include/Core/InputManager.mqh"
#include "Include/Core/PositionTracker.mqh"
#include "Include/Core/PositionHandler.mqh"
#include "Include/Core/Settings.mqh"

// GUI 모듈 포함
#include "Include/GUI/GUIManager.mqh"

// 차트 모듈 포함
#include "Include/Chart/PriceLevels.mqh"

// 유틸리티 모듈 포함
#include "Include/Utils/Utils.mqh"

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   // 자동 거래 상태 확인
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      PrintMessage("경고: 자동 거래가 비활성화되어 있습니다. 메타트레이더에서 '자동 거래 허용' 버튼을 활성화하세요.");
      MessageBox("자동 거래가 비활성화되어 있습니다.\n포지션을 자동으로 관리하려면 메타트레이더에서 '자동 거래 허용' 버튼을 활성화하세요.", "자동 거래 비활성화 경고", MB_ICONWARNING);
   }

   PrintMessage(StringFormat("--- Partial TP Manager EA (v%s) Initializing ---", EA_VERSION));
   InitInputs();

   // 새로운 GUI 패널 초기화
   if(InpShowPanel)
   {
      // GLOBAL MINIMIZE: y 시작 위치를 30으로 조정하여 전역 버튼 공간 확보
      GUIManager.Initialize(20, 30, 750, 550, InpPanelColor); 
      LoadSettings();
   }

   LoadPositions();

   // LoadPositions() 호출 후 GUI에 관리 포지션 정보 업데이트 로직 추가
   if(InpShowPanel)
   {
      GUIManager.UpdatePositionInfo();
      GUIManager.UpdateOpenPositionsDisplay();
   }

   // 차트에 가격 레벨 표시
   if(InpShowPriceLevels)
   {
      UpdateAllPriceLevels();
   }

   // 타이머 사용 설정 확인 및 타이머 시작
   if(InpUseTimer)
   {
      int timerIntervalSec = InpTimerIntervalSec;
      if(timerIntervalSec <= 0)
      {
         PrintMessage("경고: 타이머 간격(InpTimerIntervalSec)은 0보다 커야 합니다. 기본값 1초로 설정합니다.");
         timerIntervalSec = 1;
      }
      PrintMessage("타이머 모드 활성화. 간격: " + IntegerToString(timerIntervalSec) + "초");
      EventSetTimer(timerIntervalSec);
   }
   else
   {
      PrintMessage("틱 모드 활성화 (OnTick 사용)");
   }

   PrintMessage("--- EA Initialization Complete ---");
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   PrintMessage(StringFormat("--- Partial TP Manager EA (v%s) Deinitializing ---", EA_VERSION));

   if(InpUseTimer)
   {
      PrintMessage("타이머 정지 중...");
      EventKillTimer();
   }

   if(InpShowPanel)
   {
      SaveSettings();
      GUIManager.Cleanup();
   }

   if(InpShowPriceLevels)
   {
      RemoveAllPriceLevels();
   }

   CleanupPositionTracker();
   PrintMessage("--- EA Deinitialization Complete (Reason: " + IntegerToString(reason) + ") ---");
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   if(InpUseTimer)
   {
      static bool firstTick = true;
      if(firstTick && InpShowPanel)
      {
         GUIManager.UpdatePositionInfo();
         GUIManager.UpdateOpenPositionsDisplay();
         firstTick = false;
      }
      return;
   }

   static bool firstTick_OnTick = true;
   if(firstTick_OnTick && InpShowPanel)
   {
      GUIManager.UpdatePositionInfo();
      GUIManager.UpdateOpenPositionsDisplay();
      firstTick_OnTick = false;
   }

   ExecuteCoreLogic();
}

//+------------------------------------------------------------------+
//| Expert timer function                                            |
//+------------------------------------------------------------------+
void OnTimer()
{
   if(!InpUseTimer) return;
   ExecuteCoreLogic();
}

//+------------------------------------------------------------------+
//| 핵심 로직 실행 함수 (OnTick 또는 OnTimer에서 호출)             |
//+------------------------------------------------------------------+
void ExecuteCoreLogic()
{
    CheckPositionsStatus();

    if (GetTotalManagedTickets() > 0) {
        HandlePositionTriggers();
    }

    static datetime lastUpdate = 0;
    datetime currentTime = TimeCurrent();
    bool forceUpdate = (InpRefreshRate <= 0);
    bool timeToUpdate = (currentTime - lastUpdate >= (datetime)InpRefreshRate / 1000);

    if(forceUpdate || timeToUpdate)
    {
        if(InpShowPanel)
        {
            GUIManager.UpdatePositionInfo();
            GUIManager.UpdateOpenPositionsDisplay();
        }
        
        if(InpShowPriceLevels && GetTotalManagedTickets() > 0)
        {
            UpdateAllPriceLevels();
        }
        
        lastUpdate = currentTime;
        ChartRedraw();
    }
}

//+------------------------------------------------------------------+
//| Chart event handler                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
   if(InpShowPanel)
   {
      GUIManager.OnChartEvent(id, lparam, dparam, sparam);
   }

   if(InpShowPriceLevels && id == CHARTEVENT_OBJECT_DRAG)
   {
      // 드래그로 가격이 변경되었는지 확인하고, 변경되었다면 GUI 업데이트
      if(HandlePriceLevelDrag(sparam))
      {
         if(InpShowPanel)
         {
            // 데이터 매니저를 통해 패널의 입력 필드 값을 다시 로드
            CTradePanel* tradePanel = GUIManager.GetTradePanel();
            if(CheckPointer(tradePanel) != POINTER_INVALID)
            {
               CPanelDataManager* dataManager = tradePanel.GetDataManager();
               if(CheckPointer(dataManager) != POINTER_INVALID)
               {
                  dataManager.LoadPanelData(); // g_변수 -> GUI
               }
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| 메시지 출력 함수 (Print 대신 사용)                               |
//+------------------------------------------------------------------+
void PrintMessage(string message)
{
   Print(message);

   if(InpShowPanel && &GUIManager != NULL)
   {
       CLogPanel* logPanel = GUIManager.GetLogPanel();
       if(logPanel != NULL)
       {
           logPanel.AddMessage(GetFormattedTime() + " " + message);
       }
   }
}

//+------------------------------------------------------------------+
// (CheckPositionsStatus, OnTradeTransaction 함수는 변경 없음)
// ... 기존 코드와 동일 ...
//+------------------------------------------------------------------+
void CheckPositionsStatus()
{
   bool needGuiUpdate = false;

   if(GetTotalManagedTickets() == 0)
   {
      static bool wasEmpty = true;
      if(InpShowPanel && !wasEmpty)
      {
         if(CheckPointer(GUIManager.GetTradePanel()) != POINTER_INVALID) GUIManager.UpdatePositionInfo();
         wasEmpty = true;
      }
      return;
   }
   static bool wasEmpty = true;
   if(GetTotalManagedTickets() > 0)
   {
       if(wasEmpty) needGuiUpdate = true;
       wasEmpty = false;
   }

   for(int i = ArraySize(managedStates) - 1; i >= 0; i--)
   {
      if(i < 0 || i >= ArraySize(managedStates))
      {
         PrintMessage(StringFormat("경고: CheckPositionsStatus - managedStates[%d] 접근 오류.", i));
         continue;
      }

      ulong inputTicket = managedStates[i].original_input_ticket;

      if (managedStates[i].is_pending_order)
      {
         if (!OrderSelect(inputTicket))
         {
            if (HistoryOrderSelect(inputTicket))
            {
               ENUM_ORDER_STATE history_order_state = (ENUM_ORDER_STATE)OrderGetInteger(ORDER_STATE);

               switch(history_order_state)
               {
                  case ORDER_STATE_CANCELED:
                  case ORDER_STATE_REJECTED:
                  case ORDER_STATE_EXPIRED:
                     PrintMessage(StringFormat("지정가 주문 #%d 이(가) 최종 상태 %s (으)로 확인됨 (CheckPositionsStatus-History). 관리 목록에서 제거합니다.",
                                    inputTicket, OrderStatusToString(history_order_state)));
                     RemovePositionFromManaged(i);
                     needGuiUpdate = true;
                     break; 
                  case ORDER_STATE_FILLED:
                  case ORDER_STATE_PARTIAL:
                  case ORDER_STATE_STARTED:
                  case ORDER_STATE_PLACED:
                  default: 
                     break; 
               }
               continue;
            }
            else
            {
               PrintMessage(StringFormat("지정가 주문 #%d 이(가) 활성 주문 및 히스토리에서 찾을 수 없습니다 (CheckPositionsStatus). 관리 목록에서 제거합니다.", inputTicket));
               RemovePositionFromManaged(i);
               needGuiUpdate = true;
               continue;
            }
         }
      }
      else
      {
         ulong currentPositionTicket = managedStates[i].ticket;
         if(currentPositionTicket == 0) {
             PrintMessage(StringFormat("경고: 관리 포지션(입력 티켓 #%d)의 포지션 티켓이 0입니다. 확인 필요.", inputTicket));
             RemovePositionFromManaged(i);
             needGuiUpdate = true;
             continue;
         }
         if (!PositionSelectByTicket(currentPositionTicket))
         {
            PrintMessage(StringFormat("포지션 #%d 이(가) 더 이상 존재하지 않습니다. 관리 목록에서 제거합니다.", currentPositionTicket));
            RemovePositionFromManaged(i);
            needGuiUpdate = true;
            continue;
         }

         double currentVolume = PositionGetDouble(POSITION_VOLUME);
         string symbol = managedStates[i].symbol;
         double volumeStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
         if(MathAbs(currentVolume - managedStates[i].original_lots) > volumeStep / 2.0)
         {
            PrintMessage(StringFormat("포지션 #%d 의 볼륨이 변경되었습니다 (아마도 부분 청산). 관리 중인 랏 업데이트: %.2f -> %.2f",
                                       currentPositionTicket,
                                       managedStates[i].original_lots,
                                       currentVolume));
            managedStates[i].original_lots = currentVolume;
            needGuiUpdate = true;
         }
      }
   }

   if(needGuiUpdate && InpShowPanel && CheckPointer(GUIManager.GetTradePanel()) != POINTER_INVALID)
   {
      GUIManager.UpdatePositionInfo();
      GUIManager.UpdateOpenPositionsDisplay();
   }
}

//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest& request,
                        const MqlTradeResult& result)
{
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED)) return;

   if (trans.type != TRADE_TRANSACTION_DEAL_ADD && trans.type != TRADE_TRANSACTION_ORDER_DELETE)
   {
       return;
   }

   bool stateChanged = false;

   for (int i = 0; i < ArraySize(managedStates); i++)
   {
      if (managedStates[i].is_pending_order && managedStates[i].original_input_ticket == trans.order)
      {
         if (trans.type == TRADE_TRANSACTION_DEAL_ADD && trans.position > 0)
         {
            if (!managedStates[i].is_pending_order) {
                PrintMessage(StringFormat("중복 Deal Add 감지? 주문 #%d은 이미 포지션 #%d로 처리됨.", trans.order, managedStates[i].ticket));
                continue;
            }

            PrintMessage(StringFormat("거래 감지 [Deal Add]: 주문 #%d 체결 완료, 포지션 #%d 생성됨.", trans.order, trans.position));

            managedStates[i].is_pending_order = false;
            managedStates[i].ticket = trans.position;

            if (PositionSelectByTicket(managedStates[i].ticket))
            {
               managedStates[i].position_type_value = (uint)PositionGetInteger(POSITION_TYPE);
               managedStates[i].original_lots = PositionGetDouble(POSITION_VOLUME);
               managedStates[i].symbol = PositionGetString(POSITION_SYMBOL);
               managedStates[i].tp1_triggered = false;
               managedStates[i].tp2_triggered = false;
               managedStates[i].sl_triggered = false;
               managedStates[i].tp3_triggered = false;

               PrintMessage(StringFormat("포지션 #%d 정보 업데이트 완료: 타입=%s, 심볼=%s, 랏=%.2f",
                              managedStates[i].ticket,
                              PositionTypeToString((ENUM_POSITION_TYPE)managedStates[i].position_type_value),
                              managedStates[i].symbol,
                              managedStates[i].original_lots));

               CTrade trade;
               trade.SetDeviationInPoints(10);
               double final_targetSL = (managedStates[i].sl_is_limit && managedStates[i].sl_price > 0) ? managedStates[i].sl_price : 0.0;
               double final_targetTP = (managedStates[i].tp3_is_limit && managedStates[i].tp3_price > 0) ? managedStates[i].tp3_price : 0.0;

               double currentSL = PositionGetDouble(POSITION_SL);
               double currentTP = PositionGetDouble(POSITION_TP);
               bool modifyNeeded = false;
               double point = SymbolInfoDouble(managedStates[i].symbol, SYMBOL_POINT);

               if (MathAbs(currentSL - final_targetSL) > point * 0.1) modifyNeeded = true;
               if (MathAbs(currentTP - final_targetTP) > point * 0.1) modifyNeeded = true;

               if(modifyNeeded)
               {
                  if(trade.PositionModify(managedStates[i].ticket, final_targetSL, final_targetTP))
                  {
                     PrintMessage(StringFormat("포지션 #%d: 체결 후 TP/SL 설정 완료 (TP: %s, SL: %s). TP3 Mode: %s, SL Mode: %s",
                                  managedStates[i].ticket,
                                  final_targetTP > 0 ? DoubleToString(final_targetTP) : "미설정(BID모드 또는 0)",
                                  final_targetSL > 0 ? DoubleToString(final_targetSL) : "미설정(BID모드 또는 0)",
                                  managedStates[i].tp3_is_limit ? "LIMIT" : "BID",
                                  managedStates[i].sl_is_limit ? "LIMIT" : "BID"));
                  } else {
                     PrintMessage(StringFormat("포지션 #%d: 체결 후 TP/SL 설정 실패. 에러: %d, %s",
                                  managedStates[i].ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription()));
                  }
               }
               else {
                   PrintMessage(StringFormat("포지션 #%d: 체결 후 TP/SL 설정 불필요 (TP: %s, SL: %s). TP3 Mode: %s, SL Mode: %s",
                                  managedStates[i].ticket,
                                  final_targetTP > 0 ? DoubleToString(final_targetTP) : "미설정(BID모드 또는 0)",
                                  final_targetSL > 0 ? DoubleToString(final_targetSL) : "미설정(BID모드 또는 0)",
                                  managedStates[i].tp3_is_limit ? "LIMIT" : "BID",
                                  managedStates[i].sl_is_limit ? "LIMIT" : "BID"));
               }
               stateChanged = true;
            }
            else
            {
               PrintMessage(StringFormat("오류: 체결로 생성된 포지션 #%d 정보를 가져올 수 없습니다. 관리 목록에서 제거합니다.", managedStates[i].ticket));
               RemovePositionFromManaged(i);
               stateChanged = true;
               i--;
            }
            break;
         }
         else if (trans.type == TRADE_TRANSACTION_ORDER_DELETE)
         {
             if (HistoryOrderSelect(trans.order))
             {
                 ENUM_ORDER_STATE final_state = (ENUM_ORDER_STATE)OrderGetInteger(ORDER_STATE);
                 if (final_state != ORDER_STATE_FILLED && final_state != ORDER_STATE_PARTIAL)
                 {
                     PrintMessage(StringFormat("거래 감지 [Order Delete]: 주문 #%d 이(가) %s 상태로 종료됨. 관리 목록에서 제거합니다.", trans.order, OrderStatusToString(final_state)));
                     RemovePositionFromManaged(i);
                     stateChanged = true;
                     i--;
                 }
                 else
                 {
                     PrintMessage(StringFormat("거래 감지 [Order Delete]: 주문 #%d 이(가) 히스토리에서 %s 상태로 확인됨. DEAL_ADD 이벤트 처리 대기 중일 수 있음. 제거하지 않음.", trans.order, OrderStatusToString(final_state)));
                 }
             }
             else
             {
                 PrintMessage(StringFormat("거래 감지 [Order Delete]: 삭제된 주문 #%d 정보를 히스토리에서 찾을 수 없음. 제거 보류. CheckPositionsStatus에서 재확인 필요.", trans.order));
             }
             break;
         }
      }
      else if (!managedStates[i].is_pending_order && managedStates[i].ticket == trans.position && trans.position > 0)
      {
          if (trans.type == TRADE_TRANSACTION_DEAL_ADD)
          {
              if (PositionSelectByTicket(managedStates[i].ticket))
              {
                  double currentVolume = PositionGetDouble(POSITION_VOLUME);
                  double volumeStep = SymbolInfoDouble(managedStates[i].symbol, SYMBOL_VOLUME_STEP);
                  if (MathAbs(currentVolume - managedStates[i].original_lots) > volumeStep / 2.0)
                  {
                      PrintMessage(StringFormat("거래 감지 [Deal Add on Position]: 포지션 #%d 볼륨 변경 감지 (TP/SL 실행 또는 부분 청산). 랏: %.2f -> %.2f",
                                         managedStates[i].ticket, managedStates[i].original_lots, currentVolume));
                      managedStates[i].original_lots = currentVolume;
                      stateChanged = true;
                  }
              }
              else
              {
                   PrintMessage(StringFormat("거래 감지 [Deal Add results in Position Close?]: 포지션 #%d 이(가) 거래 후 존재하지 않음 (전체 청산 추정). 관리 목록에서 제거.", managedStates[i].ticket));
                   RemovePositionFromManaged(i);
                   stateChanged = true;
                   i--;
              }
          }
      }
   }

   if (stateChanged)
   {
      if(InpShowPanel && CheckPointer(GUIManager.GetTradePanel()) != POINTER_INVALID) {
           GUIManager.UpdatePositionInfo();
           GUIManager.UpdateOpenPositionsDisplay();
      }
      if(InpShowPriceLevels) UpdateAllPriceLevels();
   }
}