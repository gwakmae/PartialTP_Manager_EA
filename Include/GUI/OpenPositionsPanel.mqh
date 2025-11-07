//+------------------------------------------------------------------+
//|                     OpenPositionsPanel.mqh                       |
//|                Copyright 2023, Your Name/Company                 |
//+------------------------------------------------------------------+
#ifndef OPEN_POSITIONS_PANEL_MQH
#define OPEN_POSITIONS_PANEL_MQH

#include "GUIConstants.mqh" 
#include "GUIControls.mqh"
#include "../Utils/Utils.mqh"

struct DisplayItem
{
   ulong    ticket;
   string   symbol;
   string   typeStr;
   color    typeColor;
   double   price;
   double   sl;
   double   tp;
};

#define MAX_DISPLAY_ROWS 15

class COpenPositionsPanel
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   color    m_bgcolor;

   CChartLabel  m_lblTitle;
   CChartLabel  m_lblStatus;
   CChartLabel  m_lblHeaderSymbol;
   CChartLabel  m_lblHeaderTicket;
   CChartLabel  m_lblHeaderType;
   CChartLabel  m_lblHeaderPrice;
   CChartLabel  m_lblHeaderSL;
   CChartLabel  m_lblHeaderTP;

   CChartLabel  m_lblSymbol[MAX_DISPLAY_ROWS];
   CChartButton m_btnTicket[MAX_DISPLAY_ROWS];
   CChartLabel  m_lblType[MAX_DISPLAY_ROWS];
   CChartLabel  m_lblPrice[MAX_DISPLAY_ROWS];
   CChartLabel  m_lblSL[MAX_DISPLAY_ROWS];
   CChartLabel  m_lblTP[MAX_DISPLAY_ROWS];

   int      m_rowHeight;
   int      m_headerHeight;
   int      m_padding;
   
   bool m_isMinimized;
   CChartButton m_btnMinimize;

public:
   COpenPositionsPanel()
   {
      m_name = "OpenPositionsPanel";
      m_rowHeight = 18; 
      m_headerHeight = 20; 
      m_padding = 5;
      m_isMinimized = false;
   }

   ~COpenPositionsPanel() {}

   bool Create(const string name, const int x, const int y, const int width, int& height_ref, const color bgcolor)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_width = width;
      m_bgcolor = bgcolor;

      if(!ObjectCreate(0, m_name+"_BG", OBJ_RECTANGLE_LABEL, 0, 0, 0)) return false;
      
      int fullHeight = m_padding + m_headerHeight + m_padding + m_headerHeight + m_padding + (MAX_DISPLAY_ROWS * m_rowHeight) + m_padding;
      
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, fullHeight); 
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BGCOLOR, m_bgcolor);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_SELECTABLE, false);
      
      int title_y_pos = m_y + m_padding + -4; 
      int status_y_pos = m_y + m_padding + 4; 
      
      int title_width = 150;
      m_lblTitle.Create(m_name+"_Title", m_x+m_padding, title_y_pos, title_width, m_headerHeight, "전체 관리 대상 목록");
      m_lblTitle.SetColor(clrNavy);
      m_lblTitle.SetFontSize(10);
      
      m_btnMinimize.Create(m_name+"_MinimizeBtn", m_x + m_width - 30, m_y + 5, 25, 20, "[−]");
      m_btnMinimize.SetColor(clrBlack, clrLightGray, clrGray);

      int status_x = m_x + m_padding + title_width + 5;
      int status_width = m_width - (status_x - m_x) - m_padding;
      m_lblStatus.Create(m_name+"_Status", status_x, status_y_pos, status_width, m_headerHeight, "");
      m_lblStatus.SetColor(clrDimGray);
      m_lblStatus.SetFontSize(10);
      ObjectSetInteger(0, m_lblStatus.GetName(), OBJPROP_ANCHOR, ANCHOR_LEFT);

      int current_x_header = m_x + m_padding;
      int header_y_pos = title_y_pos + m_headerHeight + m_padding;
      
      int colWidthSymbol=80, colWidthTicket=90, colWidthType=90, colWidthPrice=90, colWidthSL=70, colWidthTP=70;
      
      m_lblHeaderSymbol.Create(m_name+"_H_Symbol", current_x_header, header_y_pos, colWidthSymbol, m_headerHeight, "통화"); current_x_header += colWidthSymbol + m_padding;
      m_lblHeaderTicket.Create(m_name+"_H_Ticket", current_x_header, header_y_pos, colWidthTicket, m_headerHeight, "티켓"); current_x_header += colWidthTicket + m_padding;
      m_lblHeaderType.Create(m_name+"_H_Type", current_x_header, header_y_pos, colWidthType, m_headerHeight, "종류"); current_x_header += colWidthType + m_padding;
      m_lblHeaderPrice.Create(m_name+"_H_Price", current_x_header, header_y_pos, colWidthPrice, m_headerHeight, "진입/지정가"); current_x_header += colWidthPrice + m_padding;
      m_lblHeaderSL.Create(m_name+"_H_SL", current_x_header, header_y_pos, colWidthSL, m_headerHeight, "S/L"); current_x_header += colWidthSL + m_padding;
      m_lblHeaderTP.Create(m_name+"_H_TP", current_x_header, header_y_pos, colWidthTP, m_headerHeight, "T/P");

      CChartLabel* headers[] = {&m_lblHeaderSymbol, &m_lblHeaderTicket, &m_lblHeaderType, &m_lblHeaderPrice, &m_lblHeaderSL, &m_lblHeaderTP};
      for(int i=0; i<ArraySize(headers); i++)
      {
         if (headers[i] != NULL && headers[i].GetName()!="") 
         {
            headers[i].SetColor(clrDimGray);
            headers[i].SetFontSize(9);
         }
      }

      int data_y_start = header_y_pos + m_headerHeight + m_padding;
      for(int i=0; i<MAX_DISPLAY_ROWS; i++)
      {
         int current_data_y = data_y_start + i * m_rowHeight;
         int current_x_data = m_x + m_padding; 

         m_lblSymbol[i].Create(m_name+"_Symbol_"+IntegerToString(i), current_x_data, current_data_y, colWidthSymbol, m_rowHeight, " ");
         current_x_data += colWidthSymbol + m_padding;
         m_btnTicket[i].Create(m_name+"_TicketBtn_"+IntegerToString(i), current_x_data, current_data_y, colWidthTicket, m_rowHeight, " ");
         m_btnTicket[i].SetColor(clrBlack, clrWhiteSmoke, clrGray);
         current_x_data += colWidthTicket + m_padding;
         m_lblType[i].Create(m_name+"_Type_"+IntegerToString(i), current_x_data, current_data_y, colWidthType, m_rowHeight, " ");
         current_x_data += colWidthType + m_padding;
         m_lblPrice[i].Create(m_name+"_Price_"+IntegerToString(i), current_x_data, current_data_y, colWidthPrice, m_rowHeight, " ");
         current_x_data += colWidthPrice + m_padding;
         m_lblSL[i].Create(m_name+"_SL_"+IntegerToString(i), current_x_data, current_data_y, colWidthSL, m_rowHeight, " ");
         current_x_data += colWidthSL + m_padding;
         m_lblTP[i].Create(m_name+"_TP_"+IntegerToString(i), current_x_data, current_data_y, colWidthTP, m_rowHeight, " ");

         CChartLabel* dataLabels[] = {&m_lblSymbol[i], &m_lblType[i], &m_lblPrice[i], &m_lblSL[i], &m_lblTP[i]};
         for(int j=0; j<ArraySize(dataLabels); j++)
         {
            if (dataLabels[j] != NULL && dataLabels[j].GetName()!="") 
            {
               dataLabels[j].SetFontSize(8);
               dataLabels[j].SetVisible(false);
            }
         }
         if(m_btnTicket[i].GetName()!="") m_btnTicket[i].SetVisible(false);
      }
      
      height_ref = fullHeight; 
      m_height = fullHeight;
      return true;
   }
   
   void Destroy()
   {
      if(ObjectFind(0, m_name+"_BG") >= 0) ObjectDelete(0, m_name+"_BG");
      if(m_lblTitle.GetName()!="") m_lblTitle.Destroy();
      if(m_lblStatus.GetName()!="") m_lblStatus.Destroy();
      if(m_btnMinimize.GetName()!="") m_btnMinimize.Destroy();
      
      CChartLabel* headers[] = {&m_lblHeaderSymbol, &m_lblHeaderTicket, &m_lblHeaderType, &m_lblHeaderPrice, &m_lblHeaderSL, &m_lblHeaderTP};
      for(int i=0; i<ArraySize(headers); i++)
      {
         if (headers[i] != NULL && headers[i].GetName()!="") headers[i].Destroy();
      }
      for(int i=0; i<MAX_DISPLAY_ROWS; i++)
      {
         if(m_lblSymbol[i].GetName()!="") m_lblSymbol[i].Destroy();
         if(m_btnTicket[i].GetName()!="") m_btnTicket[i].Destroy();
         if(m_lblType[i].GetName()!="") m_lblType[i].Destroy();
         if(m_lblPrice[i].GetName()!="") m_lblPrice[i].Destroy();
         if(m_lblSL[i].GetName()!="") m_lblSL[i].Destroy();
         if(m_lblTP[i].GetName()!="") m_lblTP[i].Destroy();
      }
      ChartRedraw();
   }

   void UpdateDisplay()
   {
      if(ObjectFind(0, m_name+"_BG") < 0 || m_isMinimized) return;

      DisplayItem items[];
      int totalPositions = PositionsTotal();
      for(int i=0; i<totalPositions; i++)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket > 0 && PositionSelectByTicket(ticket))
         {
            DisplayItem item;
            item.ticket = ticket;
            item.symbol = PositionGetString(POSITION_SYMBOL);
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            item.typeStr = PositionTypeToString(type);
            item.typeColor = (type == POSITION_TYPE_BUY) ? clrDodgerBlue : clrOrangeRed;
            item.price = PositionGetDouble(POSITION_PRICE_OPEN);
            item.sl = PositionGetDouble(POSITION_SL);
            item.tp = PositionGetDouble(POSITION_TP);
            int newSize = ArraySize(items) + 1;
            ArrayResize(items, newSize);
            items[newSize - 1] = item;
         }
      }

      int totalOrders = OrdersTotal();
      for(int i=0; i<totalOrders; i++)
      {
         ulong ticket = OrderGetTicket(i);
         if(OrderSelect(ticket))
         {
            ENUM_ORDER_TYPE type = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);
            if(type >= ORDER_TYPE_BUY_LIMIT && type <= ORDER_TYPE_SELL_STOP_LIMIT)
            {
               DisplayItem item;
               item.ticket = ticket;
               item.symbol = OrderGetString(ORDER_SYMBOL);
               item.typeStr = OrderTypeToString(type);
               item.typeColor = clrMediumPurple;
               item.price = OrderGetDouble(ORDER_PRICE_OPEN);
               item.sl = OrderGetDouble(ORDER_SL);
               item.tp = OrderGetDouble(ORDER_TP);
               int newSize = ArraySize(items) + 1;
               ArrayResize(items, newSize);
               items[newSize - 1] = item;
            }
         }
      }

      int totalItems = ArraySize(items);
      int displayCount = MathMin(totalItems, MAX_DISPLAY_ROWS);

      if(displayCount > 0)
      {
         m_lblStatus.SetText("");
         for(int i=0; i<MAX_DISPLAY_ROWS; i++) ClearRow(i);
         for(int i=0; i<MAX_DISPLAY_ROWS; i++)
         {
            bool show_row = (i < displayCount);
            m_lblSymbol[i].SetVisible(show_row);
            m_btnTicket[i].SetVisible(show_row);
            m_lblType[i].SetVisible(show_row);
            m_lblPrice[i].SetVisible(show_row);
            m_lblSL[i].SetVisible(show_row);
            m_lblTP[i].SetVisible(show_row);
         }
         for(int i=0; i<displayCount; i++)
         {
            DisplayItem currentItem = items[i];
            int digits = (int)SymbolInfoInteger(currentItem.symbol, SYMBOL_DIGITS);
            m_lblSymbol[i].SetText(currentItem.symbol);
            m_lblSymbol[i].SetColor(clrBlack);
            m_btnTicket[i].SetText(IntegerToString(currentItem.ticket));
            m_btnTicket[i].SetColor(clrBlack, clrWhiteSmoke, clrGray);
            m_lblType[i].SetText(currentItem.typeStr);
            m_lblType[i].SetColor(currentItem.typeColor);
            m_lblPrice[i].SetText(DoubleToString(currentItem.price, digits));
            m_lblPrice[i].SetColor(clrBlack);
            m_lblSL[i].SetText(currentItem.sl > 0 ? DoubleToString(currentItem.sl, digits) : "-");
            m_lblSL[i].SetColor(clrBlack);
            m_lblTP[i].SetText(currentItem.tp > 0 ? DoubleToString(currentItem.tp, digits) : "-");
            m_lblTP[i].SetColor(clrBlack);
         }
      }
      else
      {
         m_lblStatus.SetText("현재 오픈 포지션이나 대기 주문이 없습니다");
         for(int i=0; i<MAX_DISPLAY_ROWS; i++)
         {
             ClearRow(i);
             m_lblSymbol[i].SetVisible(false);
             m_btnTicket[i].SetVisible(false);
             m_lblType[i].SetVisible(false);
             m_lblPrice[i].SetVisible(false);
             m_lblSL[i].SetVisible(false);
             m_lblTP[i].SetVisible(false);
         }
      }
      ChartRedraw();
   }

private:
    void ClearRow(int rowIndex)
    {
        if (rowIndex >= 0 && rowIndex < MAX_DISPLAY_ROWS)
        {
            if(m_lblSymbol[rowIndex].GetName()!="") {m_lblSymbol[rowIndex].SetText(" "); ObjectSetInteger(0, m_lblSymbol[rowIndex].GetName(), OBJPROP_COLOR, clrNONE); }
            if(m_btnTicket[rowIndex].GetName()!="") { m_btnTicket[rowIndex].SetText(" "); m_btnTicket[rowIndex].SetColor(clrNONE, clrNONE, clrNONE); }
            if(m_lblType[rowIndex].GetName()!="")   {m_lblType[rowIndex].SetText(" ");   ObjectSetInteger(0, m_lblType[rowIndex].GetName(), OBJPROP_COLOR, clrNONE); }
            if(m_lblPrice[rowIndex].GetName()!="") {m_lblPrice[rowIndex].SetText(" "); ObjectSetInteger(0, m_lblPrice[rowIndex].GetName(), OBJPROP_COLOR, clrNONE); }
            if(m_lblSL[rowIndex].GetName()!="")    {m_lblSL[rowIndex].SetText(" ");    ObjectSetInteger(0, m_lblSL[rowIndex].GetName(), OBJPROP_COLOR, clrNONE);    }
            if(m_lblTP[rowIndex].GetName()!="")    {m_lblTP[rowIndex].SetText(" ");    ObjectSetInteger(0, m_lblTP[rowIndex].GetName(), OBJPROP_COLOR, clrNONE);    }
        }
    }

public:
    void ApplyMinimizeState(bool shouldMinimize)
    {
       CChartLabel* headers[] = {&m_lblHeaderSymbol, &m_lblHeaderTicket, &m_lblHeaderType, &m_lblHeaderPrice, &m_lblHeaderSL, &m_lblHeaderTP};
       m_lblStatus.SetVisible(!shouldMinimize);
       for(int i=0; i<ArraySize(headers); i++)
       {
           if(headers[i] != NULL) headers[i].SetVisible(!shouldMinimize);
       }
       for(int i=0; i<MAX_DISPLAY_ROWS; i++)
       {
           m_lblSymbol[i].SetVisible(!shouldMinimize);
           m_btnTicket[i].SetVisible(!shouldMinimize);
           m_lblType[i].SetVisible(!shouldMinimize);
           m_lblPrice[i].SetVisible(!shouldMinimize);
           m_lblSL[i].SetVisible(!shouldMinimize);
           m_lblTP[i].SetVisible(!shouldMinimize);
       }
       
       if(shouldMinimize)
       {
           ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, MINIMIZED_PANEL_HEIGHT);
           m_btnMinimize.SetText("[+]");
       }
       else
       {
           ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, m_height);
           m_btnMinimize.SetText("[−]");
           UpdateDisplay();
       }
       ChartRedraw();
    }
    
    void ToggleMinimize()
    {
       m_isMinimized = !m_isMinimized;
       ApplyMinimizeState(m_isMinimized);
    }
    
    void Minimize()
    {
       m_isMinimized = true;
       ApplyMinimizeState(true);
    }
    
    void Maximize()
    {
       m_isMinimized = false;
       ApplyMinimizeState(false);
    }

    int GetCurrentHeight() const
    {
       if(m_isMinimized) return MINIMIZED_PANEL_HEIGHT;
       else return m_height;
    }
    
    void MovePanel(int newX, int newY)
    {
       int dx = newX - m_x;
       int dy = newY - m_y;
       if(dx == 0 && dy == 0) return;

       m_x = newX; m_y = newY;
       
       ObjectSetInteger(0, m_name+"_BG", OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, m_name+"_BG", OBJPROP_XDISTANCE) + dx);
       ObjectSetInteger(0, m_name+"_BG", OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, m_name+"_BG", OBJPROP_YDISTANCE) + dy);

       CChartLabel* allLabels[] = {&m_lblTitle, &m_lblStatus, &m_lblHeaderSymbol, &m_lblHeaderTicket, &m_lblHeaderType, &m_lblHeaderPrice, &m_lblHeaderSL, &m_lblHeaderTP};
       for(int i=0; i<ArraySize(allLabels); i++)
       {
          ObjectSetInteger(0, allLabels[i].GetName(), OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, allLabels[i].GetName(), OBJPROP_XDISTANCE) + dx);
          ObjectSetInteger(0, allLabels[i].GetName(), OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, allLabels[i].GetName(), OBJPROP_YDISTANCE) + dy);
       }
       
       ObjectSetInteger(0, m_btnMinimize.GetName(), OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, m_btnMinimize.GetName(), OBJPROP_XDISTANCE) + dx);
       ObjectSetInteger(0, m_btnMinimize.GetName(), OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, m_btnMinimize.GetName(), OBJPROP_YDISTANCE) + dy);

       for(int i=0; i<MAX_DISPLAY_ROWS; i++)
       {
          string names_to_move[6] = {m_lblSymbol[i].GetName(), m_btnTicket[i].GetName(), m_lblType[i].GetName(), m_lblPrice[i].GetName(), m_lblSL[i].GetName(), m_lblTP[i].GetName()};
          for(int j=0; j<6; j++)
          {
             ObjectSetInteger(0, names_to_move[j], OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, names_to_move[j], OBJPROP_XDISTANCE) + dx);
             ObjectSetInteger(0, names_to_move[j], OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, names_to_move[j], OBJPROP_YDISTANCE) + dy);
          }
       }
    }
};

#endif