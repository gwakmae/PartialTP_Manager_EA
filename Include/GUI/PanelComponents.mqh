//+------------------------------------------------------------------+
//|                       PanelComponents.mqh                        |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef PANEL_COMPONENTS_MQH
#define PANEL_COMPONENTS_MQH

#include "GUIControls.mqh"
#include "../Core/InputManager.mqh"

#define PC_INPUT_FIELD_HEIGHT 20
#define PC_BUTTON_HEIGHT 20
#define PC_DETAIL_LABEL_HEIGHT 18
#define PC_VERTICAL_GAP 5
#define PC_DETAIL_LABEL_GAP 2
#define PC_HORIZONTAL_GAP 5

#define PC_ROW_BLOCK_HEIGHT (PC_INPUT_FIELD_HEIGHT + PC_VERTICAL_GAP + (PC_DETAIL_LABEL_HEIGHT * 3) + (PC_DETAIL_LABEL_GAP * 2))

class CPanelComponents
{
private:
   string   m_panelName;
   int      m_width;

   CChartLabel m_lblTitle;
   CChartLabel m_lblPositionInfo;

   CChartLabel m_lblPositionDetails[5];
   CChartLabel m_lblPositionDetailsExtra[5];
   CChartLabel m_lblPositionDetailsTP3SL[5];

   CChartButton m_btnUpdate;
   CChartButton m_btnClear;

   CChartEdit   m_editTicket[5];
   CChartEdit   m_editTP1Price[5];
   CChartEdit   m_editTP1Lot[5];
   CChartEdit   m_editTP2Price[5];
   CChartEdit   m_editTP2Lot[5];
   CChartEdit   m_editTP3Price[5];
   CChartButton m_btnTP3Mode[5];
   CChartEdit   m_editSLPrice[5];
   CChartButton m_btnSLMode[5];

   CChartButton m_btnRowApply[5];
   CChartButton m_btnRowClear[5];

   CChartLabel m_lblHeader[9];

   int m_focusedRow;
   int m_focusedCol;

public:
   CPanelComponents() : m_focusedRow(0), m_focusedCol(0), m_width(0) {}

   void Initialize(const string panelName, int x, int y, int width, int height, color bgcolor)
   {
      m_panelName = panelName;
      m_width = width;

      m_lblTitle.Create(m_panelName+"_Title", x+10, y+10, 300, 20, "Partial TP Manager v1.09");
      m_lblTitle.SetColor(clrNavy);
      m_lblTitle.SetFontSize(10);

      m_lblPositionInfo.Create(m_panelName+"_PosInfo", x+10, y+35, width-20, 20, "관리 중인 포지션: 없음");
      m_lblPositionInfo.SetColor(clrGreen);
      m_lblPositionInfo.SetFontSize(9);

      CreateHeaderLabels(x, y);
      CreateInputFieldsAndRowButtons(x, y);
      CreateGlobalButtons(x, y, height);
   }

   void CreateHeaderLabels(int x, int y)
   {
      int current_x = x + 10;
      int header_y = y + 60;
      int col_width = 80;
      int mode_btn_width = 80;

      m_lblHeader[0].Create(m_panelName+"_H1", current_x, header_y, col_width, 20, "티켓 번호"); current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[1].Create(m_panelName+"_H2", current_x, header_y, col_width, 20, "TP1 가격"); current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[2].Create(m_panelName+"_H3", current_x, header_y, col_width, 20, "TP1 랏");   current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[3].Create(m_panelName+"_H4", current_x, header_y, col_width, 20, "TP2 가격"); current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[4].Create(m_panelName+"_H5", current_x, header_y, col_width, 20, "TP2 랏");   current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[5].Create(m_panelName+"_H6", current_x, header_y, col_width, 20, "TP3 가격"); current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[6].Create(m_panelName+"_H7", current_x, header_y, mode_btn_width, 20, "TP3 모드"); current_x += mode_btn_width + PC_HORIZONTAL_GAP;
      m_lblHeader[7].Create(m_panelName+"_H8", current_x, header_y, col_width, 20, "SL 가격");  current_x += col_width + PC_HORIZONTAL_GAP;
      m_lblHeader[8].Create(m_panelName+"_H9", current_x, header_y, mode_btn_width, 20, "SL 모드");

      for(int i=0; i<9; i++)
      {
         m_lblHeader[i].SetColor(clrNavy);
         m_lblHeader[i].SetFontSize(9);
      }
      
      CreateDottedDivider(m_panelName+"_HeaderDivider1", x + 93, y+60, 20, clrDarkGray);
      CreateDottedDivider(m_panelName+"_HeaderDivider2", x + 262, y+60, 20, clrDarkGray);
      CreateDottedDivider(m_panelName+"_HeaderDivider3", x + 432, y+60, 20, clrDarkGray);
      CreateDottedDivider(m_panelName+"_HeaderDivider4", x + 602, y+60, 20, clrDarkGray);
   }

   void CreateDottedDivider(string baseName, int x, int y, int height, color clr)
   {
      int dotHeight = 3, gapHeight = 2, dotWidth = 2;
      int totalDots = height / (dotHeight + gapHeight);
      for(int i = 0; i < totalDots; i++)
      {
         int dotY = y + i * (dotHeight + gapHeight);
         string dotName = baseName + "_Dot_" + IntegerToString(i);
         ObjectCreate(0, dotName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
         ObjectSetInteger(0, dotName, OBJPROP_XDISTANCE, x);
         ObjectSetInteger(0, dotName, OBJPROP_YDISTANCE, dotY);
         ObjectSetInteger(0, dotName, OBJPROP_XSIZE, dotWidth);
         ObjectSetInteger(0, dotName, OBJPROP_YSIZE, dotHeight);
         ObjectSetInteger(0, dotName, OBJPROP_COLOR, clr);
         ObjectSetInteger(0, dotName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, dotName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, dotName, OBJPROP_SELECTABLE, false);
      }
   }

   void CreateInputFieldsAndRowButtons(int x, int y)
   {
      int y_offset = y + 85;
      int col_width = 80;
      int mode_btn_width = 80;
      int action_btn_width = 70;
      int action_btn_height = PC_BUTTON_HEIGHT;
      int details_label_width = 585;

      for(int i=0; i<5; i++)
      {
         int current_x = x + 10;
         m_editTicket[i].Create(m_panelName+"_Ticket_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, ""); current_x += col_width + PC_HORIZONTAL_GAP;
         m_editTP1Price[i].Create(m_panelName+"_TP1P_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, ""); current_x += col_width + PC_HORIZONTAL_GAP;
         m_editTP1Lot[i].Create(m_panelName+"_TP1L_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, "");   current_x += col_width + PC_HORIZONTAL_GAP;
         m_editTP2Price[i].Create(m_panelName+"_TP2P_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, ""); current_x += col_width + PC_HORIZONTAL_GAP;
         m_editTP2Lot[i].Create(m_panelName+"_TP2L_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, "");   current_x += col_width + PC_HORIZONTAL_GAP;
         m_editTP3Price[i].Create(m_panelName+"_TP3P_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, ""); current_x += col_width + PC_HORIZONTAL_GAP;
         m_btnTP3Mode[i].Create(m_panelName+"_TP3Mode_"+IntegerToString(i), current_x, y_offset, mode_btn_width, PC_BUTTON_HEIGHT, g_tp3_is_limit[i+1] ? "LIMIT" : "BID");
         m_btnTP3Mode[i].SetColor(clrWhite, g_tp3_is_limit[i+1] ? clrDarkGreen : clrDarkBlue, clrBlack); current_x += mode_btn_width + PC_HORIZONTAL_GAP;
         m_editSLPrice[i].Create(m_panelName+"_SL_"+IntegerToString(i), current_x, y_offset, col_width, PC_INPUT_FIELD_HEIGHT, ""); current_x += col_width + PC_HORIZONTAL_GAP;
         m_btnSLMode[i].Create(m_panelName+"_SLMode_"+IntegerToString(i), current_x, y_offset, mode_btn_width, PC_BUTTON_HEIGHT, g_sl_is_limit[i+1] ? "LIMIT" : "BID");
         m_btnSLMode[i].SetColor(clrWhite, g_sl_is_limit[i+1] ? clrDarkGreen : clrDarkBlue, clrBlack);

         int y_row_buttons = y_offset + PC_INPUT_FIELD_HEIGHT + PC_VERTICAL_GAP;
         int block_start_x = x + 10 + (col_width + PC_HORIZONTAL_GAP) * 7;
         int block_end_x = block_start_x + col_width + PC_HORIZONTAL_GAP + mode_btn_width;
         int block_width = block_end_x - block_start_x;
         int buttons_total_width = action_btn_width + PC_HORIZONTAL_GAP + action_btn_width;
         int button_start_x = block_start_x + (block_width - buttons_total_width) / 2;

         m_btnRowApply[i].Create(m_panelName+"_RowApply_"+IntegerToString(i), button_start_x, y_row_buttons, action_btn_width, action_btn_height, "적용");
         m_btnRowApply[i].SetColor(clrWhite, clrBlue, clrLightBlue);
         m_btnRowClear[i].Create(m_panelName+"_RowClear_"+IntegerToString(i), button_start_x + action_btn_width + PC_HORIZONTAL_GAP, y_row_buttons, action_btn_width, action_btn_height, "지우기");
         m_btnRowClear[i].SetColor(clrWhite, clrRed, clrPink);

         int y_details_start = y_offset + PC_INPUT_FIELD_HEIGHT + PC_VERTICAL_GAP;
         m_lblPositionDetails[i].Create(m_panelName+"_PosDetails_"+IntegerToString(i), x+10, y_details_start, details_label_width, PC_DETAIL_LABEL_HEIGHT, "");
         m_lblPositionDetails[i].SetColor(clrDarkGreen); m_lblPositionDetails[i].SetFontSize(8);
         m_lblPositionDetailsExtra[i].Create(m_panelName+"_PosDetailsExtra_"+IntegerToString(i), x+10, y_details_start + PC_DETAIL_LABEL_HEIGHT + PC_DETAIL_LABEL_GAP, details_label_width, PC_DETAIL_LABEL_HEIGHT, "");
         m_lblPositionDetailsExtra[i].SetColor(clrDarkGreen); m_lblPositionDetailsExtra[i].SetFontSize(8);
         m_lblPositionDetailsTP3SL[i].Create(m_panelName+"_PosDetailsTP3SL_"+IntegerToString(i), x+10, y_details_start + (PC_DETAIL_LABEL_HEIGHT + PC_DETAIL_LABEL_GAP) * 2, details_label_width, PC_DETAIL_LABEL_HEIGHT, "");
         m_lblPositionDetailsTP3SL[i].SetColor(clrDarkGreen); m_lblPositionDetailsTP3SL[i].SetFontSize(8);
         
         y_offset += PC_ROW_BLOCK_HEIGHT;
      }
   }

    void CreateGlobalButtons(int x, int y, int height)
    {
        int y_start_of_first_row = y + 85;
        int y_offset_for_5th_row_block = y_start_of_first_row + PC_ROW_BLOCK_HEIGHT * 4;
        int end_of_5th_row_content_y = y_offset_for_5th_row_block + PC_INPUT_FIELD_HEIGHT + PC_VERTICAL_GAP + (PC_DETAIL_LABEL_HEIGHT * 3) + (PC_DETAIL_LABEL_GAP * 2);
        int btn_y = end_of_5th_row_content_y + PC_VERTICAL_GAP;

        m_btnUpdate.Create(m_panelName+"_BtnUpdate", x+10, btn_y, 120, 30, "설정 적용");
        m_btnUpdate.SetColor(clrWhite, clrBlue, clrLightBlue);
        m_btnClear.Create(m_panelName+"_BtnClear", x+140, btn_y, 120, 30, "모두 지우기");
        m_btnClear.SetColor(clrWhite, clrRed, clrPink);
    }

   void Cleanup()
   {
      m_lblTitle.Destroy();
      m_lblPositionInfo.Destroy();
      for(int i=0; i<9; i++) m_lblHeader[i].Destroy();
      
      for(int div=1; div<=4; div++)
      {
         string baseName = m_panelName+"_HeaderDivider"+IntegerToString(div);
         int maxDots = 20/(2+2) + 2;
         for(int d=0; d<maxDots; d++) 
            ObjectDelete(0, baseName+"_Dot_"+IntegerToString(d));
      }
      for(int i=0; i<5; i++)
      {
         m_editTicket[i].Destroy(); 
         m_editTP1Price[i].Destroy(); 
         m_editTP1Lot[i].Destroy();
         m_editTP2Price[i].Destroy(); 
         m_editTP2Lot[i].Destroy(); 
         m_editTP3Price[i].Destroy();
         m_btnTP3Mode[i].Destroy(); 
         m_editSLPrice[i].Destroy(); 
         m_btnSLMode[i].Destroy();
         m_lblPositionDetails[i].Destroy(); 
         m_lblPositionDetailsExtra[i].Destroy();
         m_lblPositionDetailsTP3SL[i].Destroy(); 
         m_btnRowApply[i].Destroy(); 
         m_btnRowClear[i].Destroy();
      }

      m_btnUpdate.Destroy(); 
      m_btnClear.Destroy();
   }
   
    void SetVisibility(bool isVisible)
    {
       m_lblPositionInfo.SetVisible(isVisible);
       for(int i=0; i<9; i++) 
          m_lblHeader[i].SetVisible(isVisible);
       
       for(int div=1; div<=4; div++)
       {
          string baseName = m_panelName+"_HeaderDivider"+IntegerToString(div);
          int maxDots = 20/(2+2) + 2;
          for(int d=0; d<maxDots; d++)
          {
             long mask = isVisible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
             ObjectSetInteger(0, baseName+"_Dot_"+IntegerToString(d), OBJPROP_TIMEFRAMES, mask);
          }
       }
       
       for(int i=0; i<5; i++)
       {
           m_editTicket[i].SetVisible(isVisible);
           m_editTP1Price[i].SetVisible(isVisible);
           m_editTP1Lot[i].SetVisible(isVisible);
           m_editTP2Price[i].SetVisible(isVisible);
           m_editTP2Lot[i].SetVisible(isVisible);
           m_editTP3Price[i].SetVisible(isVisible);
           m_btnTP3Mode[i].SetVisible(isVisible);
           m_editSLPrice[i].SetVisible(isVisible);
           m_btnSLMode[i].SetVisible(isVisible);
           m_btnRowApply[i].SetVisible(isVisible);
           m_btnRowClear[i].SetVisible(isVisible);
           m_lblPositionDetails[i].SetVisible(isVisible);
           m_lblPositionDetailsExtra[i].SetVisible(isVisible);
           m_lblPositionDetailsTP3SL[i].SetVisible(isVisible);
       }

       m_btnUpdate.SetVisible(isVisible);
       m_btnClear.SetVisible(isVisible);
    }

    void AdjustPanelSize(const string name, int x, int y, int& height)
    {
       long btnY_long = ObjectGetInteger(0, name+"_BtnUpdate", OBJPROP_YDISTANCE);
       long btnHeight_long = ObjectGetInteger(0, name+"_BtnUpdate", OBJPROP_YSIZE);
       int btnY = (int)btnY_long;
       int btnHeightVal = (int)btnHeight_long;
       int lastControlY = btnY + btnHeightVal + 15;
       height = MathMax(lastControlY - y, 500);
       ObjectSetInteger(0, name+"_BG", OBJPROP_YSIZE, height);
       ChartRedraw();
    }

   CChartEdit* GetTicketEdit(int index) { return &m_editTicket[index]; }
   CChartEdit* GetTP1PriceEdit(int index) { return &m_editTP1Price[index]; }
   CChartEdit* GetTP1LotEdit(int index) { return &m_editTP1Lot[index]; }
   CChartEdit* GetTP2PriceEdit(int index) { return &m_editTP2Price[index]; }
   CChartEdit* GetTP2LotEdit(int index) { return &m_editTP2Lot[index]; }
   CChartEdit* GetTP3PriceEdit(int index) { return &m_editTP3Price[index]; }
   CChartEdit* GetSLPriceEdit(int index) { return &m_editSLPrice[index]; }
   CChartButton* GetTP3ModeButton(int index) { return &m_btnTP3Mode[index]; }
   CChartButton* GetSLModeButton(int index) { return &m_btnSLMode[index]; }
   CChartButton* GetRowApplyButton(int index) { return &m_btnRowApply[index]; }
   CChartButton* GetRowClearButton(int index) { return &m_btnRowClear[index]; }
   CChartLabel* GetPositionInfoLabel() { return &m_lblPositionInfo; }
   CChartLabel* GetPositionDetailsLabel(int index) { return &m_lblPositionDetails[index]; }
   CChartLabel* GetPositionDetailsExtraLabel(int index) { return &m_lblPositionDetailsExtra[index]; }
   CChartLabel* GetPositionDetailsTP3SLLabel(int index) { return &m_lblPositionDetailsTP3SL[index]; }
   string GetPanelName() { return m_panelName; }

   void HighlightField(int row, int col, bool highlight)
   {
      if(row < 0 || row > 4 || col < 0 || col > 6) return;
      color bgColor = highlight ? clrLightYellow : clrWhite;
      color borderColor = highlight ? clrOrange : clrGray;
      switch(col)
      {
         case 0: m_editTicket[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 1: m_editTP1Price[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 2: m_editTP1Lot[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 3: m_editTP2Price[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 4: m_editTP2Lot[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 5: m_editTP3Price[row].SetColor(clrBlack, bgColor, borderColor); break;
         case 6: m_editSLPrice[row].SetColor(clrBlack, bgColor, borderColor); break;
      }
   }

   void SetFocusedField(int row, int col) { m_focusedRow = row; m_focusedCol = col; }
   int GetFocusedRow() { return m_focusedRow; }
   int GetFocusedCol() { return m_focusedCol; }
};

#endif