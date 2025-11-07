//+------------------------------------------------------------------+
//|                       PanelDataManager.mqh                       |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef PANEL_DATA_MANAGER_MQH
#define PANEL_DATA_MANAGER_MQH

#import "PartialTP_Manager_EA.ex5"
   void PrintMessage(string message);
#import

#include "PanelComponents.mqh"
#include "../Core/InputManager.mqh"
#include "../Core/PositionTracker.mqh" // PositionTracker.mqh 포함
#include "../Chart/PriceLevels.mqh"
#include "../Core/Settings.mqh" // Settings.mqh 포함 (SaveSettings 위함)


class CPanelDataManager
{
private:
   CPanelComponents* m_components;

public:
   CPanelDataManager() : m_components(NULL) {}

   // 초기화
   void Initialize(CPanelComponents* components)
   {
      m_components = components;
   }

   // 패널 데이터 로드
   void LoadPanelData()
   {
      if(!m_components) return;

      // LoadSettings()는 EA 시작 시 OnInit에서 호출되므로, 여기서는 g_ 변수 값을 사용
      LoadSettings(); // GUI 로드 시점에 최신 설정 파일 내용 반영

      // 입력 필드에 값 설정
      for(int i=0; i<5; i++)
      {
         CChartEdit* ticketEdit = m_components.GetTicketEdit(i);
         CChartEdit* tp1PriceEdit = m_components.GetTP1PriceEdit(i);
         CChartEdit* tp1LotEdit = m_components.GetTP1LotEdit(i);
         CChartEdit* tp2PriceEdit = m_components.GetTP2PriceEdit(i);
         CChartEdit* tp2LotEdit = m_components.GetTP2LotEdit(i);
         CChartEdit* tp3PriceEdit = m_components.GetTP3PriceEdit(i);
         CChartEdit* slPriceEdit = m_components.GetSLPriceEdit(i);
         CChartButton* tp3ModeBtn = m_components.GetTP3ModeButton(i);
         CChartButton* slModeBtn = m_components.GetSLModeButton(i);

         if(ticketEdit == NULL) continue; // Null 체크 추가

         if(g_tickets[i+1] > 0)
            ticketEdit.SetText(IntegerToString(g_tickets[i+1]));
         else
            ticketEdit.SetText("");

         if(g_tp1_prices[i+1] > 0)
            tp1PriceEdit.SetText(DoubleToString(g_tp1_prices[i+1], _Digits));
         else
            tp1PriceEdit.SetText("");

         if(g_tp1_lots[i+1] > 0)
            tp1LotEdit.SetText(DoubleToString(g_tp1_lots[i+1], 2));
         else
            tp1LotEdit.SetText("");

         if(g_tp2_prices[i+1] > 0)
            tp2PriceEdit.SetText(DoubleToString(g_tp2_prices[i+1], _Digits));
         else
            tp2PriceEdit.SetText("");

         if(g_tp2_lots[i+1] > 0)
            tp2LotEdit.SetText(DoubleToString(g_tp2_lots[i+1], 2));
         else
            tp2LotEdit.SetText("");

         if(g_tp3_prices[i+1] > 0)
            tp3PriceEdit.SetText(DoubleToString(g_tp3_prices[i+1], _Digits));
         else
            tp3PriceEdit.SetText("");

         // TP3/SL 모드 버튼 설정
         tp3ModeBtn.SetText(g_tp3_is_limit[i+1] ? "LIMIT" : "BID");
         tp3ModeBtn.SetColor(clrWhite, g_tp3_is_limit[i+1] ? clrDarkGreen : clrDarkBlue, clrBlack);

         if(g_sl_prices[i+1] > 0)
            slPriceEdit.SetText(DoubleToString(g_sl_prices[i+1], _Digits));
         else
            slPriceEdit.SetText("");

         // SL 모드 버튼 설정
         slModeBtn.SetText(g_sl_is_limit[i+1] ? "LIMIT" : "BID");
         slModeBtn.SetColor(clrWhite, g_sl_is_limit[i+1] ? clrDarkGreen : clrDarkBlue, clrBlack);
      }
       // LoadPositions() 및 UpdateAllPriceLevels()은 UpdateInputsFromGUI 또는 개별 행 업데이트 시 호출
      // LoadPositions(); // 여기서 호출하면 무한 루프 가능성 있음
      if(InpShowPanel) GUIManager.UpdatePositionInfo(); // GUI 표시 업데이트
      if(InpShowPriceLevels) UpdateAllPriceLevels(); // 가격 레벨 업데이트
   }

   // 입력 필드 값 업데이트 (전체 적용 버튼)
   void UpdateInputsFromGUI()
   {
      if(!m_components) return;

      for(int i=0; i<5; i++)
      {
         CChartEdit* ticketEdit = m_components.GetTicketEdit(i);
         CChartEdit* tp1PriceEdit = m_components.GetTP1PriceEdit(i);
         CChartEdit* tp1LotEdit = m_components.GetTP1LotEdit(i);
         CChartEdit* tp2PriceEdit = m_components.GetTP2PriceEdit(i);
         CChartEdit* tp2LotEdit = m_components.GetTP2LotEdit(i);
         CChartEdit* tp3PriceEdit = m_components.GetTP3PriceEdit(i);
         CChartEdit* slPriceEdit = m_components.GetSLPriceEdit(i);
         CChartButton* tp3ModeBtn = m_components.GetTP3ModeButton(i);
         CChartButton* slModeBtn = m_components.GetSLModeButton(i);

         if(ticketEdit == NULL) continue; // Null 체크 추가

         g_tickets[i+1] = StringToInteger(ticketEdit.GetText());
         g_tp1_prices[i+1] = StringToDouble(tp1PriceEdit.GetText());
         g_tp1_lots[i+1] = StringToDouble(tp1LotEdit.GetText());
         g_tp2_prices[i+1] = StringToDouble(tp2PriceEdit.GetText());
         g_tp2_lots[i+1] = StringToDouble(tp2LotEdit.GetText());
         g_tp3_prices[i+1] = StringToDouble(tp3PriceEdit.GetText());
         g_sl_prices[i+1] = StringToDouble(slPriceEdit.GetText());
         g_tp3_is_limit[i+1] = (tp3ModeBtn.GetText() == "LIMIT");
         g_sl_is_limit[i+1] = (slModeBtn.GetText() == "LIMIT");
      }

      // --- 오류 코드의 g_triggered 초기화 부분 제거 ---

      // 포지션 다시 로드 (내부적으로 managedStates 초기화 및 재생성)
      LoadPositions();

      // 가격 레벨 업데이트
      if(InpShowPriceLevels)
      {
         UpdateAllPriceLevels();
      }

      SaveSettings(); // 변경된 설정 저장
      PrintMessage("GUI에서 입력값 전체 갱신 및 저장 완료");
   }

   // 모든 입력 필드 지우기 (전체 지우기 버튼)
   void ClearAllInputs()
   {
      if(!m_components) return;

      for(int i=0; i<5; i++)
      {
         CChartEdit* ticketEdit = m_components.GetTicketEdit(i);
         CChartEdit* tp1PriceEdit = m_components.GetTP1PriceEdit(i);
         CChartEdit* tp1LotEdit = m_components.GetTP1LotEdit(i);
         CChartEdit* tp2PriceEdit = m_components.GetTP2PriceEdit(i);
         CChartEdit* tp2LotEdit = m_components.GetTP2LotEdit(i);
         CChartEdit* tp3PriceEdit = m_components.GetTP3PriceEdit(i);
         CChartEdit* slPriceEdit = m_components.GetSLPriceEdit(i);
         CChartButton* tp3ModeBtn = m_components.GetTP3ModeButton(i);
         CChartButton* slModeBtn = m_components.GetSLModeButton(i);
         CChartLabel* detailsLabel = m_components.GetPositionDetailsLabel(i);
         CChartLabel* detailsExtraLabel = m_components.GetPositionDetailsExtraLabel(i);
         CChartLabel* detailsTP3SLLabel = m_components.GetPositionDetailsTP3SLLabel(i);

         if(ticketEdit == NULL) continue; // Null 체크

         ticketEdit.SetText("");
         tp1PriceEdit.SetText("");
         tp1LotEdit.SetText("");
         tp2PriceEdit.SetText("");
         tp2LotEdit.SetText("");
         tp3PriceEdit.SetText("");
         slPriceEdit.SetText("");

         // TP3/SL 모드 버튼 기본값 (BID)으로 초기화
         tp3ModeBtn.SetText("BID"); // 기본값 설정
         tp3ModeBtn.SetColor(clrWhite, clrDarkBlue, clrBlack);
         g_tp3_is_limit[i+1] = false; // 전역 변수도 업데이트

         slModeBtn.SetText("BID"); // 기본값 설정
         slModeBtn.SetColor(clrWhite, clrDarkBlue, clrBlack);
         g_sl_is_limit[i+1] = false; // 전역 변수도 업데이트

         // 포지션 정보 초기화
         detailsLabel.SetText("");
         detailsExtraLabel.SetText("");
         detailsTP3SLLabel.SetText("");
      }

      // 전역 변수 초기화
      for(int i=1; i<=MAX_TICKETS_INPUT; i++) // MAX_TICKETS_INPUT 사용
      {
         g_tickets[i] = 0;
         g_tp1_prices[i] = 0;
         g_tp1_lots[i] = 0;
         g_tp2_prices[i] = 0;
         g_tp2_lots[i] = 0;
         g_tp3_prices[i] = 0;
         g_sl_prices[i] = 0;
         g_tp3_is_limit[i] = false; // 기본값 false (BID)
         g_sl_is_limit[i] = false;  // 기본값 false (BID)
      }

      // 포지션 다시 로드
      LoadPositions();

      // 가격 레벨 제거
      if(InpShowPriceLevels)
      {
         RemoveAllPriceLevels();
      }

      SaveSettings(); // 변경된 설정 저장
      PrintMessage("모든 입력값 초기화 및 저장 완료");
   }

   // === 추가된 부분 (오류코드에서 가져옴, g_triggered 관련 코드 제거) ===
   // 단일 행의 입력값 업데이트 (행별 적용 버튼)
   void UpdateSingleRowFromGUI(int row)
   {
      if(!m_components || row < 0 || row >= 5) return; // 범위 체크 추가

      CChartEdit* ticketEdit = m_components.GetTicketEdit(row);
      CChartEdit* tp1PriceEdit = m_components.GetTP1PriceEdit(row);
      CChartEdit* tp1LotEdit = m_components.GetTP1LotEdit(row);
      CChartEdit* tp2PriceEdit = m_components.GetTP2PriceEdit(row);
      CChartEdit* tp2LotEdit = m_components.GetTP2LotEdit(row);
      CChartEdit* tp3PriceEdit = m_components.GetTP3PriceEdit(row);
      CChartEdit* slPriceEdit = m_components.GetSLPriceEdit(row);
      CChartButton* tp3ModeBtn = m_components.GetTP3ModeButton(row);
      CChartButton* slModeBtn = m_components.GetSLModeButton(row);

      if(ticketEdit == NULL) return; // Null 체크

      g_tickets[row+1] = StringToInteger(ticketEdit.GetText());
      g_tp1_prices[row+1] = StringToDouble(tp1PriceEdit.GetText());
      g_tp1_lots[row+1] = StringToDouble(tp1LotEdit.GetText());
      g_tp2_prices[row+1] = StringToDouble(tp2PriceEdit.GetText());
      g_tp2_lots[row+1] = StringToDouble(tp2LotEdit.GetText());
      g_tp3_prices[row+1] = StringToDouble(tp3PriceEdit.GetText());
      g_sl_prices[row+1] = StringToDouble(slPriceEdit.GetText());
      g_tp3_is_limit[row+1] = (tp3ModeBtn.GetText() == "LIMIT");
      g_sl_is_limit[row+1] = (slModeBtn.GetText() == "LIMIT");

      // --- 오류 코드의 g_triggered 초기화 부분 제거 ---

      // 포지션 다시 로드
      LoadPositions();

      // 가격 레벨 업데이트
      if(InpShowPriceLevels)
      {
         UpdateAllPriceLevels();
      }

      SaveSettings(); // 변경된 설정 저장
      PrintMessage("행 " + IntegerToString(row+1) + "의 데이터 갱신 및 저장 완료");
   }

   // 단일 행 지우기 (행별 지우기 버튼)
   void ClearSingleRow(int row)
   {
      if(!m_components || row < 0 || row >= 5) return; // 범위 체크 추가

      CChartEdit* ticketEdit = m_components.GetTicketEdit(row);
      CChartEdit* tp1PriceEdit = m_components.GetTP1PriceEdit(row);
      CChartEdit* tp1LotEdit = m_components.GetTP1LotEdit(row);
      CChartEdit* tp2PriceEdit = m_components.GetTP2PriceEdit(row);
      CChartEdit* tp2LotEdit = m_components.GetTP2LotEdit(row);
      CChartEdit* tp3PriceEdit = m_components.GetTP3PriceEdit(row);
      CChartEdit* slPriceEdit = m_components.GetSLPriceEdit(row);
      CChartButton* tp3ModeBtn = m_components.GetTP3ModeButton(row);
      CChartButton* slModeBtn = m_components.GetSLModeButton(row);
      CChartLabel* detailsLabel = m_components.GetPositionDetailsLabel(row);
      CChartLabel* detailsExtraLabel = m_components.GetPositionDetailsExtraLabel(row);
      CChartLabel* detailsTP3SLLabel = m_components.GetPositionDetailsTP3SLLabel(row);

      if(ticketEdit == NULL) return; // Null 체크

      ticketEdit.SetText("");
      tp1PriceEdit.SetText("");
      tp1LotEdit.SetText("");
      tp2PriceEdit.SetText("");
      tp2LotEdit.SetText("");
      tp3PriceEdit.SetText("");
      slPriceEdit.SetText("");

      // TP3/SL 모드 버튼 초기화
      tp3ModeBtn.SetText("BID");
      tp3ModeBtn.SetColor(clrWhite, clrDarkBlue, clrBlack);
      slModeBtn.SetText("BID");
      slModeBtn.SetColor(clrWhite, clrDarkBlue, clrBlack);

      // 포지션 정보 초기화
      detailsLabel.SetText("");
      detailsExtraLabel.SetText("");
      detailsTP3SLLabel.SetText("");

      // 전역 변수 초기화
      g_tickets[row+1] = 0;
      g_tp1_prices[row+1] = 0;
      g_tp1_lots[row+1] = 0;
      g_tp2_prices[row+1] = 0;
      g_tp2_lots[row+1] = 0;
      g_tp3_prices[row+1] = 0;
      g_sl_prices[row+1] = 0;
      g_tp3_is_limit[row+1] = false;
      g_sl_is_limit[row+1] = false;

      // 포지션 다시 로드
      LoadPositions();

      // 가격 레벨 업데이트
      if(InpShowPriceLevels)
      {
         UpdateAllPriceLevels(); // 해당 행 관련 레벨만 지워지도록 할 수도 있지만, 전체 업데이트가 안전
      }

      SaveSettings(); // 변경된 설정 저장
      PrintMessage("행 " + IntegerToString(row+1) + "의 입력값 초기화 및 저장 완료");
   }
   // ================================================================

public:
   // --- 새로 추가하는 함수 ---
   bool SetTicketInFirstEmptySlot(ulong ticket)
   {
       if(!m_components) return false;

       // 1. 이미 관리 중인 티켓인지 확인 (중복 추가 방지)
       for(int i=1; i<=MAX_TICKETS_INPUT; i++)
       {
          if(g_tickets[i] == ticket)
          {
             PrintMessage(StringFormat("티켓 #%d 은(는) 이미 슬롯 %d에서 관리 중입니다.", ticket, i));
             MessageBox(StringFormat("티켓 #%d 은(는) 이미 관리 중입니다.", ticket), "알림", MB_ICONINFORMATION);
             return false;
          }
       }

       // 2. 메인 패널에서 비어있는 첫 번째 슬롯 찾기
       int emptySlot = -1;
       for(int i=0; i<5; i++)
       {
          CChartEdit* ticketEdit = m_components.GetTicketEdit(i);
          if(ticketEdit != NULL && ticketEdit.GetText() == "")
          {
             emptySlot = i;
             break;
          }
       }
       
       if(emptySlot != -1)
       {
          // --- 로직 수정 시작 ---

          // 3. 티켓에서 기존 SL/TP 정보 가져오기
          double sl_price = 0.0;
          double tp_price = 0.0;
          string symbol = "";
          int digits = _Digits; // 기본 자릿수

          if(PositionSelectByTicket(ticket)) // 포지션인 경우
          {
              sl_price = PositionGetDouble(POSITION_SL);
              tp_price = PositionGetDouble(POSITION_TP);
              symbol = PositionGetString(POSITION_SYMBOL);
          }
          else if(OrderSelect(ticket)) // 대기 주문인 경우
          {
              sl_price = OrderGetDouble(ORDER_SL);
              tp_price = OrderGetDouble(ORDER_TP);
              symbol = OrderGetString(ORDER_SYMBOL);
          }
          
          if(symbol != "") digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);


          // 4. 가져온 정보로 GUI 필드를 미리 채우기
          m_components.GetTicketEdit(emptySlot).SetText(IntegerToString(ticket));

          if(tp_price > 0)
          {
             m_components.GetTP3PriceEdit(emptySlot).SetText(DoubleToString(tp_price, digits));
             m_components.GetTP3ModeButton(emptySlot).SetText("LIMIT");
             m_components.GetTP3ModeButton(emptySlot).SetColor(clrWhite, clrDarkGreen, clrBlack);
          }
          
          if(sl_price > 0)
          {
             m_components.GetSLPriceEdit(emptySlot).SetText(DoubleToString(sl_price, digits));
             m_components.GetSLModeButton(emptySlot).SetText("LIMIT");
             m_components.GetSLModeButton(emptySlot).SetColor(clrWhite, clrDarkGreen, clrBlack);
          }

          // 5. 마지막으로, 업데이트된 GUI 정보를 기반으로 EA 상태 갱신
          UpdateSingleRowFromGUI(emptySlot);
          
          PrintMessage(StringFormat("목록에서 클릭한 #%d 을(를) 관리 슬롯 %d에 추가했습니다.", ticket, emptySlot + 1));
          return true;
          
          // --- 로직 수정 끝 ---
       }
       else
       {
            // 비어있는 슬롯이 없을 경우 알림
            PrintMessage("모든 관리 슬롯이 사용 중입니다. 더 이상 추가할 수 없습니다.");
            MessageBox("모든 관리 슬롯이 사용 중입니다.", "알림", MB_ICONINFORMATION);
       }
       
       return false;
   }
   // --- 함수 추가 끝 ---
};

#endif // PANEL_DATA_MANAGER_MQH
