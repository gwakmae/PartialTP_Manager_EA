//+------------------------------------------------------------------+
//|                     PositionInfoDisplay.mqh                      |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef POSITION_INFO_DISPLAY_MQH
#define POSITION_INFO_DISPLAY_MQH

#include "PanelComponents.mqh"
#include "../Core/PositionTracker.mqh"

class CPositionInfoDisplay
{
private:
   CPanelComponents* m_components;
   
public:
   CPositionInfoDisplay() : m_components(NULL) {}
   
   // 초기화
   void Initialize(CPanelComponents* components)
   {
      m_components = components;
   }
   
   // 포지션 정보 업데이트
   void UpdatePositionInfo()
   {
      if(!m_components) return;
      
      CChartLabel* infoLabel = m_components.GetPositionInfoLabel();
      if(!infoLabel) return; // infoLabel도 Null 체크

      int numManaged = GetTotalManagedTickets(); 

      if(numManaged == 0)
      {
         infoLabel.SetText("관리 중인 포지션/주문: 없음");
         for(int i=0; i<5; i++) { // 모든 GUI 슬롯에 대해 반복
             CChartLabel* detailsLabel = m_components.GetPositionDetailsLabel(i);
             CChartLabel* detailsExtraLabel = m_components.GetPositionDetailsExtraLabel(i);
             CChartLabel* detailsTP3SLLabel = m_components.GetPositionDetailsTP3SLLabel(i);
             
             // numManaged == 0 일 때도 빈 슬롯에 대한 기본 텍스트 설정
             if(detailsLabel) detailsLabel.SetText("포지션 미할당 (티켓 번호를 입력하세요)");
             if(detailsExtraLabel) detailsExtraLabel.SetText("TP1/TP2: (설정값 입력 대기 중)");
             if(detailsTP3SLLabel) detailsTP3SLLabel.SetText("TP3/SL: (설정값 입력 대기 중)");
         }
         ChartRedraw(); // 변경사항 반영
         return; 
      }
      
      // numManaged > 0 인 경우
      infoLabel.SetText("관리 중인 포지션/주문: " + IntegerToString(numManaged) + "개");
      
      for(int i=0; i<5; i++) // GUI 입력 필드 5개에 대해
      {
         CChartLabel* detailsLabel = m_components.GetPositionDetailsLabel(i);
         CChartLabel* detailsExtraLabel = m_components.GetPositionDetailsExtraLabel(i);
         CChartLabel* detailsTP3SLLabel = m_components.GetPositionDetailsTP3SLLabel(i);
         
         // 각 라벨 포인터 유효성 검사
         if(!detailsLabel || !detailsExtraLabel || !detailsTP3SLLabel) continue;

         ulong guiTicket = g_tickets[i+1]; 

         if(guiTicket == 0) // 해당 GUI 슬롯이 비어있는 경우 (티켓 번호 입력 없음)
         {
            detailsLabel.SetText("포지션 미할당 (티켓 번호를 입력하세요)");
            detailsExtraLabel.SetText("TP1/TP2: (설정값 입력 대기 중)");
            detailsTP3SLLabel.SetText("TP3/SL: (설정값 입력 대기 중)");
         }
         else // 해당 GUI 슬롯에 티켓 번호가 입력된 경우
         {
            bool foundInManaged = false;
            for(int j=0; j<ArraySize(managedStates); j++) 
            {
               if(managedStates[j].original_input_ticket == guiTicket)
               {
                  foundInManaged = true;
                  int digits = (int)SymbolInfoInteger(managedStates[j].symbol, SYMBOL_DIGITS);

                  if (managedStates[j].is_pending_order)
                  {
                     // ... (기존 지정가 주문 정보 표시 로직) ...
                     string orderSymbol = managedStates[j].symbol; // OrderSelect 안되어도 접근 가능하도록 수정
                     if(OrderSelect(managedStates[j].original_input_ticket)) orderSymbol = OrderGetString(ORDER_SYMBOL);


                     string orderTypeStr = OrderTypeToString(managedStates[j].pending_order_type);
                     string basicInfo = StringFormat("주문 #%d (%s @ %s, %s) 체결 대기중. 랏: %.2f",
                                          managedStates[j].original_input_ticket,
                                          orderSymbol, 
                                          DoubleToString(managedStates[j].pending_order_open_price, digits),
                                          orderTypeStr,
                                          managedStates[j].original_lots);
                     detailsLabel.SetText(basicInfo);

                     string tp1tp2Info = "";
                     if(managedStates[j].tp1_price > 0 && managedStates[j].tp1_lots > 0)
                        tp1tp2Info += "TP1: " + DoubleToString(managedStates[j].tp1_price, digits) + 
                                      " (" + DoubleToString(managedStates[j].tp1_lots, 2) + "랏)";
                     if(managedStates[j].tp2_price > 0 && managedStates[j].tp2_lots > 0) {
                        if(tp1tp2Info != "") tp1tp2Info += " | ";
                        tp1tp2Info += "TP2: " + DoubleToString(managedStates[j].tp2_price, digits) + 
                                      " (" + DoubleToString(managedStates[j].tp2_lots, 2) + "랏)";
                     }
                     detailsExtraLabel.SetText(tp1tp2Info != "" ? tp1tp2Info : "TP1/TP2 (체결 후 적용)");

                     string tp3slInfo = "";
                     if(managedStates[j].tp3_price > 0)
                        tp3slInfo += "주문TP: " + DoubleToString(managedStates[j].tp3_price, digits);
                     if(managedStates[j].sl_price > 0) {
                        if(tp3slInfo != "") tp3slInfo += " | ";
                        tp3slInfo += "주문SL: " + DoubleToString(managedStates[j].sl_price, digits);
                     }
                     detailsTP3SLLabel.SetText(tp3slInfo != "" ? tp3slInfo : "주문 TP/SL 정보 없음");
                  }
                  else // 오픈 포지션
                  {
                     // ... (기존 오픈 포지션 정보 표시 로직) ...
                     ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)managedStates[j].position_type_value;
                     string basicInfo = StringFormat("포지션 #%d (%s, %s), 진입랏: %.2f",
                                          managedStates[j].ticket, 
                                          managedStates[j].symbol,
                                          PositionTypeToString(posType), 
                                          managedStates[j].original_lots);
                     detailsLabel.SetText(basicInfo);
            
                     string tp1tp2Info = "";
                     if(managedStates[j].tp1_price > 0 && managedStates[j].tp1_lots > 0) {
                        tp1tp2Info += "TP1: " + DoubleToString(managedStates[j].tp1_price, digits) + 
                                      " (" + DoubleToString(managedStates[j].tp1_lots, 2) + "랏)";
                        if(managedStates[j].tp1_triggered) tp1tp2Info += "(완료)";
                     }
                     if(managedStates[j].tp2_price > 0 && managedStates[j].tp2_lots > 0) {
                        if(tp1tp2Info != "") tp1tp2Info += " | ";
                        tp1tp2Info += "TP2: " + DoubleToString(managedStates[j].tp2_price, digits) + 
                                      " (" + DoubleToString(managedStates[j].tp2_lots, 2) + "랏)";
                        if(managedStates[j].tp2_triggered) tp1tp2Info += "(완료)";
                     }

                     if (tp1tp2Info == "")
                     {
                        tp1tp2Info = "TP1/TP2: 미설정"; // TP1, TP2가 설정되지 않았음을 명확히 표시
                     }

                     detailsExtraLabel.SetText(tp1tp2Info);
            
                     string tp3slInfo = "";
                     if(managedStates[j].tp3_price > 0) {
                        double remainingLots = managedStates[j].original_lots; 
                        if (PositionSelectByTicket(managedStates[j].ticket)) remainingLots = PositionGetDouble(POSITION_VOLUME);

                        tp3slInfo += "TP3: " + DoubleToString(managedStates[j].tp3_price, digits) + 
                                     " (" + DoubleToString(remainingLots,2) + "랏, " +
                                     (managedStates[j].tp3_is_limit ? "LIMIT" : "BID") + ")";
                        if(managedStates[j].tp3_triggered) tp3slInfo += "(완료)";
                     }
                     if(managedStates[j].sl_price > 0) {
                        if(tp3slInfo != "") tp3slInfo += " | ";
                         double remainingLots = managedStates[j].original_lots;
                         if (PositionSelectByTicket(managedStates[j].ticket)) remainingLots = PositionGetDouble(POSITION_VOLUME);
                        tp3slInfo += "SL: " + DoubleToString(managedStates[j].sl_price, digits) + 
                                     " (" + DoubleToString(remainingLots,2) + "랏, " +
                                     (managedStates[j].sl_is_limit ? "LIMIT" : "BID") + ")";
                        if(managedStates[j].sl_triggered) tp3slInfo += "(완료)";
                     }
                     detailsTP3SLLabel.SetText(tp3slInfo);
                  }
                  break; 
               }
            }
      
            if(!foundInManaged) // GUI에 입력은 되어있으나, 관리 목록에 없는 경우 (예: 이미 청산된 포지션 티켓)
            {
               detailsLabel.SetText("티켓 #" + (string)guiTicket + ": 현재 관리 대상 아님");
               detailsExtraLabel.SetText("(정보 없음)");
               detailsTP3SLLabel.SetText("");
            }
         }
      }
      ChartRedraw(); 
   }
};

#endif // POSITION_INFO_DISPLAY_MQH