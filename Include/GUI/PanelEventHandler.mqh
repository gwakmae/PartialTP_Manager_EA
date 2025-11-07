//+------------------------------------------------------------------+
//|                      PanelEventHandler.mqh                       |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef PANEL_EVENT_HANDLER_MQH
#define PANEL_EVENT_HANDLER_MQH

#include "PanelComponents.mqh"
#include "PanelDataManager.mqh"
#include "../Core/InputManager.mqh" // g_ 변수 사용 위해 추가

class CPanelEventHandler
{
private:
   CPanelComponents* m_components;
   CPanelDataManager* m_dataManager;


public:
   CPanelEventHandler() : m_components(NULL), m_dataManager(NULL) {}

   // 초기화
   void Initialize(CPanelComponents* components, CPanelDataManager* dataManager)
   {
      m_components = components;
      m_dataManager = dataManager;
   }

   // 차트 이벤트 처리
   void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
   {
      if(!m_components || !m_dataManager) return;

      string panelName = m_components.GetPanelName();

      // 객체 클릭 이벤트 처리
      if(id == CHARTEVENT_OBJECT_CLICK)
      {
         // 업데이트 버튼 클릭
         if(sparam == panelName+"_BtnUpdate")
         {
            m_dataManager.UpdateInputsFromGUI();
         }
         // 지우기 버튼 클릭
         else if(sparam == panelName+"_BtnClear")
         {
            m_dataManager.ClearAllInputs();
         }
         // 입력 필드, 모드 버튼, 행 버튼 클릭 처리
         else
         {
            HandleFieldClick(sparam);
            HandleModeButtonClick(sparam);
            HandleRowButtonClick(sparam);  // === 추가된 부분 (오류코드에서 가져옴) ===
         }
      }
      // 키보드 이벤트 처리
      else if(id == CHARTEVENT_KEYDOWN)
      {
         // Tab 키 처리
         if(lparam == 9) // Tab 키 코드
         {
             FocusNextField();
             // 기본 Tab 동작 방지 (필요 시)
             // ChartSetInteger(0, CHART_EVENT_KEYDOWN, 0); // 이 방법은 효과 없을 수 있음
         }
         // Enter 키 처리
         else if(lparam == 13) // Enter 키 코드
         {
            m_dataManager.UpdateInputsFromGUI();
            // 기본 Enter 동작 방지 (필요 시)
            // ChartSetInteger(0, CHART_EVENT_KEYDOWN, 0);
         }
      }
   }

   // 입력 필드 클릭 처리
   void HandleFieldClick(const string& sparam)
   {
      if(!m_components) return;
      string panelName = m_components.GetPanelName();
      int focusedRow = m_components.GetFocusedRow();
      int focusedCol = m_components.GetFocusedCol();

      for(int row=0; row<5; row++)
      {
         // 열 0부터 6까지만 편집 필드임
         for(int col=0; col<7; col++)
         {
            string fieldName = "";

            switch(col)
            {
               case 0: fieldName = panelName+"_Ticket_"+IntegerToString(row); break;
               case 1: fieldName = panelName+"_TP1P_"+IntegerToString(row); break;
               case 2: fieldName = panelName+"_TP1L_"+IntegerToString(row); break;
               case 3: fieldName = panelName+"_TP2P_"+IntegerToString(row); break;
               case 4: fieldName = panelName+"_TP2L_"+IntegerToString(row); break;
               case 5: fieldName = panelName+"_TP3P_"+IntegerToString(row); break;
               case 6: fieldName = panelName+"_SL_"+IntegerToString(row); break;
            }

            if(sparam == fieldName)
            {
               // 이전 필드 하이라이트 제거
               m_components.HighlightField(focusedRow, focusedCol, false);
               // 새 포커스 설정 및 하이라이트
               m_components.SetFocusedField(row, col);
               m_components.HighlightField(row, col, true);
               ChartRedraw(); // 변경사항 즉시 반영
               return; // 해당 필드를 찾았으므로 루프 종료
            }
         }
      }
      // 필드를 클릭한 것이 아니라면, 현재 포커스된 필드 하이라이트 제거
      // m_components.HighlightField(focusedRow, focusedCol, false);
      // m_components.SetFocusedField(-1, -1); // 포커스 해제 (선택 사항)
      // ChartRedraw();
   }

   // 모드 버튼 클릭 처리
   void HandleModeButtonClick(const string& sparam)
   {
      if(!m_components) return;
      string panelName = m_components.GetPanelName();

      for(int row=0; row<5; row++)
      {
         // TP3 모드 버튼 클릭 처리
         if(sparam == panelName+"_TP3Mode_"+IntegerToString(row))
         {
            // 모드 전환 (전역 변수 업데이트)
            g_tp3_is_limit[row+1] = !g_tp3_is_limit[row+1];
            CChartButton* btn = m_components.GetTP3ModeButton(row);
            if(btn) // Null 체크
            {
               btn.SetText(g_tp3_is_limit[row+1] ? "LIMIT" : "BID");
               btn.SetColor(clrWhite, g_tp3_is_limit[row+1] ? clrDarkGreen : clrDarkBlue, clrBlack);
               ChartRedraw(); // 변경사항 즉시 반영
            }
            // 변경된 모드를 즉시 저장하거나, "적용" 버튼 클릭 시 저장하도록 선택
            // SaveSettings(); // 즉시 저장 시
            break; // 해당 버튼 처리 완료
         }

         // SL 모드 버튼 클릭 처리
         if(sparam == panelName+"_SLMode_"+IntegerToString(row))
         {
            // 모드 전환 (전역 변수 업데이트)
            g_sl_is_limit[row+1] = !g_sl_is_limit[row+1];
            CChartButton* btn = m_components.GetSLModeButton(row);
            if(btn) // Null 체크
            {
               btn.SetText(g_sl_is_limit[row+1] ? "LIMIT" : "BID");
               btn.SetColor(clrWhite, g_sl_is_limit[row+1] ? clrDarkGreen : clrDarkBlue, clrBlack);
               ChartRedraw(); // 변경사항 즉시 반영
            }
            // SaveSettings(); // 즉시 저장 시
            break; // 해당 버튼 처리 완료
         }
      }
   }

   // 다음 입력 필드로 포커스 이동
   void FocusNextField()
   {
      if(!m_components) return;
      int row = m_components.GetFocusedRow();
      int col = m_components.GetFocusedCol();

      // 현재 포커스된 필드 비활성화
      m_components.HighlightField(row, col, false);

      // 다음 필드로 이동 (편집 필드만 순환: 0~6)
      col++;
      if(col > 6) // 마지막 SL 가격 필드를 넘어가면
      {
         col = 0; // 첫 번째 티켓 번호 필드로
         row++;
         if(row > 4) // 마지막 행을 넘어가면
            row = 0; // 첫 번째 행으로
      }

      // 새 필드 활성화
      m_components.SetFocusedField(row, col);
      m_components.HighlightField(row, col, true);
      ChartRedraw();
   }

   // === 추가된 부분 (오류코드에서 가져옴) ===
   // 행별 버튼 클릭 처리
   void HandleRowButtonClick(const string& sparam)
   {
      if(!m_components || !m_dataManager) return;
      string panelName = m_components.GetPanelName();

      for(int row=0; row<5; row++)
      {
         // 행별 적용 버튼 클릭 처리
         if(sparam == panelName+"_RowApply_"+IntegerToString(row))
         {
            // 해당 행의 데이터만 업데이트
            m_dataManager.UpdateSingleRowFromGUI(row);
            break; // 처리 완료
         }

         // 행별 지우기 버튼 클릭 처리
         if(sparam == panelName+"_RowClear_"+IntegerToString(row))
         {
            // 해당 행의 데이터만 지우기
            m_dataManager.ClearSingleRow(row);
            break; // 처리 완료
         }
      }
   }
   // =======================================
};

#endif // PANEL_EVENT_HANDLER_MQH