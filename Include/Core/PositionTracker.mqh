//+------------------------------------------------------------------+
//|                        PositionTracker.mqh                       |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef POSITION_TRACKER_MQH
#define POSITION_TRACKER_MQH

#include <Trade\Trade.mqh>
#include "../Utils/Utils.mqh" // Utils.mqh 에 OrderTypeToString 추가 필요
#include "../Core/InputManager.mqh" // g_ 변수 사용

// 포지션 상태 구조체
struct PositionState
{
   // 공통 필드
   ulong    ticket;             // 포지션 티켓 (체결 후). 주문 상태일 때는 0.
   ulong    original_input_ticket; // 사용자가 GUI에 입력한 티켓 (주문 티켓 또는 포지션 티켓)
   string   symbol;
   double   tp1_price;
   double   tp1_lots;
   double   tp2_price;
   double   tp2_lots;
   double   tp3_price; 
   double   sl_price;  
   bool     tp1_triggered;
   bool     tp2_triggered;
   bool     tp3_triggered;
   bool     sl_triggered;
   double   original_lots;    // 포지션의 진입 랏 / 주문의 랏
   bool     tp3_is_limit;
   bool     sl_is_limit;

   // 상태 구분
   bool     is_pending_order; // true면 지정가 주문, false면 오픈 포지션

   // 포지션 전용 필드 (is_pending_order == false 일 때 유효)
   // ENUM_POSITION_TYPE position_type; // 기존 코드
   uint     position_type_value;   // 수정: uint 타입으로 변경 (0: Buy, 1: Sell, UINT_MAX: None/Pending)

   // 지정가 주문 전용 필드 (is_pending_order == true 일 때 유효)
   ENUM_ORDER_TYPE    pending_order_type; 
   double             pending_order_open_price; // 주문의 지정가
};

PositionState managedStates[];
// int totalManagedTickets = 0; // 이제 ArraySize(managedStates)를 사용하므로 이 변수는 없어도 됨

//+------------------------------------------------------------------+
//| 포지션 로드 함수                                                 |
//+------------------------------------------------------------------+
void LoadPositions()
{
   ArrayFree(managedStates);
   // totalManagedTickets = 0; // 불필요

   for(int i=1; i<=MAX_TICKETS_INPUT; i++)
   {
      ulong inputTicket = g_tickets[i];
      if(inputTicket == 0) continue;

      bool loaded = false;
      int idx = -1;

      if(OrderSelect(inputTicket))
      {
         ENUM_ORDER_TYPE orderType = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);
         if(orderType == ORDER_TYPE_BUY_LIMIT || orderType == ORDER_TYPE_SELL_LIMIT ||
            orderType == ORDER_TYPE_BUY_STOP || orderType == ORDER_TYPE_SELL_STOP ||
            orderType == ORDER_TYPE_BUY_STOP_LIMIT || orderType == ORDER_TYPE_SELL_STOP_LIMIT)
         {
            idx = ArrayResize(managedStates, ArraySize(managedStates) + 1) -1;
            managedStates[idx].original_input_ticket = inputTicket;
            managedStates[idx].ticket = 0;
            managedStates[idx].is_pending_order = true;
            managedStates[idx].symbol = OrderGetString(ORDER_SYMBOL);
            managedStates[idx].pending_order_type = orderType;
            managedStates[idx].pending_order_open_price = OrderGetDouble(ORDER_PRICE_OPEN);
            managedStates[idx].original_lots = OrderGetDouble(ORDER_VOLUME_INITIAL);
            managedStates[idx].tp1_price = g_tp1_prices[i];
            managedStates[idx].tp1_lots = g_tp1_lots[i];
            managedStates[idx].tp2_price = g_tp2_prices[i];
            managedStates[idx].tp2_lots = g_tp2_lots[i];
            managedStates[idx].tp3_price = g_tp3_prices[i];
            managedStates[idx].sl_price = g_sl_prices[i];
            managedStates[idx].tp1_triggered = false;
            managedStates[idx].tp2_triggered = false;
            managedStates[idx].tp3_triggered = false;
            managedStates[idx].sl_triggered = false;
            managedStates[idx].tp3_is_limit = g_tp3_is_limit[i];
            managedStates[idx].sl_is_limit = g_sl_is_limit[i];
            // managedStates[idx].position_type = (ENUM_POSITION_TYPE)UINT_MAX; // 기존 코드
            managedStates[idx].position_type_value = UINT_MAX; // 수정: 직접 값 할당 (경고 없음)
            loaded = true;
            PrintMessage(StringFormat("지정가 주문 로드: #%d, 심볼: %s, 타입: %s, 지정가: %s, 랏: %.2f",
                           inputTicket, managedStates[idx].symbol, OrderTypeToString(orderType),
                           DoubleToString(managedStates[idx].pending_order_open_price, (int)SymbolInfoInteger(managedStates[idx].symbol, SYMBOL_DIGITS)), // <<< 수정: (int) 캐스팅 추가
                           managedStates[idx].original_lots));
         }
      }

      if(!loaded && PositionSelectByTicket(inputTicket))
      {
         idx = ArrayResize(managedStates, ArraySize(managedStates) + 1) -1;
         managedStates[idx].original_input_ticket = inputTicket;
         managedStates[idx].ticket = inputTicket;
         managedStates[idx].is_pending_order = false;
         managedStates[idx].symbol = PositionGetString(POSITION_SYMBOL);
         // managedStates[idx].position_type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         managedStates[idx].position_type_value = (uint)PositionGetInteger(POSITION_TYPE); // 수정: uint로 캐스팅하여 할당
         managedStates[idx].original_lots = PositionGetDouble(POSITION_VOLUME);
         managedStates[idx].tp1_price = g_tp1_prices[i];
         managedStates[idx].tp1_lots = g_tp1_lots[i];
         managedStates[idx].tp2_price = g_tp2_prices[i];
         managedStates[idx].tp2_lots = g_tp2_lots[i];
         managedStates[idx].tp3_price = g_tp3_prices[i];
         managedStates[idx].sl_price = g_sl_prices[i];
         managedStates[idx].tp1_triggered = false;
         managedStates[idx].tp2_triggered = false;
         managedStates[idx].tp3_triggered = false;
         managedStates[idx].sl_triggered = false;
         managedStates[idx].tp3_is_limit = g_tp3_is_limit[i];
         managedStates[idx].sl_is_limit = g_sl_is_limit[i];
         managedStates[idx].pending_order_type = (ENUM_ORDER_TYPE)UINT_MAX;
         managedStates[idx].pending_order_open_price = 0.0;
         loaded = true;
         PrintMessage(StringFormat("오픈 포지션 로드: #%d, 심볼: %s, 타입: %s, 랏: %.2f",
                       inputTicket, managedStates[idx].symbol,
                       PositionTypeToString((ENUM_POSITION_TYPE)managedStates[idx].position_type_value), // 읽을 때 캐스팅
                       managedStates[idx].original_lots));
      }

      if(!loaded)
      {
         PrintMessage(StringFormat("경고: 티켓 #%d 포지션 또는 지정가 주문을 찾을 수 없습니다", inputTicket));
      }
   }
   // totalManagedTickets = ArraySize(managedStates); // 불필요
   PrintMessage(StringFormat("총 %d 개의 포지션/지정가 주문이 관리 중입니다", ArraySize(managedStates))); // ArraySize 사용
   
   if(InpShowPanel && CheckPointer(GUIManager.GetTradePanel()) != POINTER_INVALID)
   {
      GUIManager.UpdatePositionInfo();
   }
}

//+------------------------------------------------------------------+
//| 관리 목록에서 포지션 제거                                        |
//+------------------------------------------------------------------+
void RemovePositionFromManaged(int index)
{
   if(index < 0 || index >= ArraySize(managedStates)) return;
   
   // 배열 요소 이동
   for(int i=index; i<ArraySize(managedStates)-1; i++)
   {
      managedStates[i] = managedStates[i+1];
   }
   
   // 배열 크기 축소
   if (ArraySize(managedStates) > 0) { // 배열이 비어있지 않을 때만 리사이즈
      ArrayResize(managedStates, ArraySize(managedStates)-1);
   }
   
   // totalManagedTickets = ArraySize(managedStates); // 업데이트된 크기로 totalManagedTickets 갱신 // 삭제됨
}

//+------------------------------------------------------------------+
//| 관리 중인 총 티켓 수 반환                                        |
//+------------------------------------------------------------------+
int GetTotalManagedTickets()
{
   // return totalManagedTickets; // 이 변수를 계속 업데이트하거나 ArraySize를 사용
   return ArraySize(managedStates);
}

//+------------------------------------------------------------------+
//| 포지션 트래커 정리                                               |
//+------------------------------------------------------------------+
void CleanupPositionTracker()
{
   ArrayFree(managedStates);
   // totalManagedTickets = 0; // 불필요
}

#endif