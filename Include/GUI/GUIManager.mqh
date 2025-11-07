//+------------------------------------------------------------------+
//|                           GUIManager.mqh                         |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef GUI_MANAGER_MQH
#define GUI_MANAGER_MQH

#include <Controls\Dialog.mqh>
#include <Controls\Edit.mqh>
#include <Controls\Button.mqh>
#include <Controls\Label.mqh>
#include "GUIControls.mqh"
#include "TradePanel.mqh"
#include "LogPanel.mqh"
#include "OpenPositionsPanel.mqh"

class CGUIManager
{
private:
   CTradePanel m_tradePanel;
   CLogPanel m_logPanel;
   COpenPositionsPanel m_openPositionsPanel;
   
   int m_initial_x;
   int m_initial_y;

   // GLOBAL MINIMIZE: 전역 제어 버튼 및 상태 변수 추가
   CChartButton m_btnGlobalMinimize;
   bool m_isGloballyMinimized;

public:
   CGUIManager() 
   {
      m_isGloballyMinimized = false; // GLOBAL MINIMIZE
   }
   ~CGUIManager() {}

   bool Initialize(int x, int y, int width, int height, color bgColor)
   {
      m_initial_x = x;
      m_initial_y = y;

      m_btnGlobalMinimize.Create("GlobalMinimizeBtn", x, 5, 120, 20, "[전체 숨기기]");
      m_btnGlobalMinimize.SetColor(clrBlack, clrGold, clrGoldenrod);

      if(!m_tradePanel.Create("TradePanel", x, y, width, height, bgColor))
         return false;

      RearrangeRightPanels(); 

      m_openPositionsPanel.UpdateDisplay();
      
      ChartRedraw();
      return true;
   }
   
   void RearrangeRightPanels()
   {
      int tradePanelWidth = 780; 
      int gap = 10;
      int rightPanelX = m_initial_x + tradePanelWidth + gap;
      int rightPanelWidth = 540;
      int logPanelHeight = 130;

      if(ObjectFind(0, "LogPanel_BG") < 0)
      {
         if(!m_logPanel.Create("LogPanel", rightPanelX, m_initial_y, rightPanelWidth, logPanelHeight, InpPanelColor))
            return;
      }
      else
      {
         m_logPanel.MovePanel(rightPanelX, m_initial_y);
      }

      int openPositionsPanelY = m_initial_y + m_logPanel.GetCurrentHeight() + gap;
      int openPositionsPanelHeight = 0; 
      
      if(ObjectFind(0, "OpenPositionsPanel_BG") < 0)
      {
         if(!m_openPositionsPanel.Create("OpenPositionsPanel", rightPanelX, openPositionsPanelY, rightPanelWidth, openPositionsPanelHeight, InpPanelColor))
            return;
      }
      else
      {
         m_openPositionsPanel.MovePanel(rightPanelX, openPositionsPanelY);
      }
      
      ChartRedraw();
   }

   void Cleanup()
   {
      m_btnGlobalMinimize.Destroy();
      m_tradePanel.Destroy();
      m_logPanel.Destroy();
      m_openPositionsPanel.Destroy();
      ChartRedraw();
   }

   void AddLogMessage(string message)
   {
      if (&m_logPanel == NULL) return;
      m_logPanel.AddMessage(message);
   }

   void UpdatePositionInfo()
   {
      if (&m_tradePanel == NULL) return;
      m_tradePanel.UpdatePositionInfo();
   }

   void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
   {
      if(id == CHARTEVENT_OBJECT_CLICK && sparam == m_btnGlobalMinimize.GetName())
      {
         ToggleGlobalMinimize();
         return;
      }
      
      if(id == CHARTEVENT_OBJECT_CLICK)
      {
         if(StringFind(sparam, "TradePanel_MinimizeBtn") == 0)
         {
            m_tradePanel.ToggleMinimize();
            return;
         }
         if(StringFind(sparam, "LogPanel_MinimizeBtn") == 0)
         {
            m_logPanel.ToggleMinimize();
            RearrangeRightPanels();
            return;
         }
         if(StringFind(sparam, "OpenPositionsPanel_MinimizeBtn") == 0)
         {
            m_openPositionsPanel.ToggleMinimize();
            return;
         }
      }
      
      if(id == CHARTEVENT_OBJECT_CLICK && StringFind(sparam, "OpenPositionsPanel_TicketBtn_") == 0)
      {
          string ticketStr = ObjectGetString(0, sparam, OBJPROP_TEXT);
          ulong ticket = (ulong)StringToInteger(ticketStr);
          if (ticket > 0 && &m_tradePanel != NULL)
          {
              m_tradePanel.AddTicketToFirstEmptySlot(ticket); 
          }
          return;
      }

      if (&m_tradePanel == NULL) return;
      m_tradePanel.OnChartEvent(id, lparam, dparam, sparam);

      if(id == CHARTEVENT_CHART_CHANGE) {
          UpdatePanelColors();
      }
   }

   void UpdateOpenPositionsDisplay()
   {
       if (&m_openPositionsPanel == NULL) return;
       m_openPositionsPanel.UpdateDisplay();
       ChartRedraw();
   }

   CTradePanel* GetTradePanel() { return &m_tradePanel; }
   CLogPanel* GetLogPanel() { return &m_logPanel; }
   COpenPositionsPanel* GetOpenPositionsPanel() { return &m_openPositionsPanel; }
   
   void ToggleGlobalMinimize()
   {
      m_isGloballyMinimized = !m_isGloballyMinimized;
      
      if(m_isGloballyMinimized)
      {
         m_tradePanel.Minimize();
         m_logPanel.Minimize();
         m_openPositionsPanel.Minimize();
         m_btnGlobalMinimize.SetText("[전체 보이기]");
      }
      else
      {
         m_tradePanel.Maximize();
         m_logPanel.Maximize();
         m_openPositionsPanel.Maximize();
         m_btnGlobalMinimize.SetText("[전체 숨기기]");
      }
      
      RearrangeRightPanels();
      ChartRedraw();
   }

   void UpdatePanelColors()
   {
       color chartBgColor = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
       color panelBgColor;
       int r = chartBgColor & 0xFF;
       int g = (chartBgColor >> 8) & 0xFF;
       int b = (chartBgColor >> 16) & 0xFF;
       double brightness = (r + g + b) / 3.0;
    
       if(brightness < 128) {
           panelBgColor = C'40,40,40';
       } else {
           panelBgColor = C'240,240,240';
       }
    
       if(&m_tradePanel != NULL)
           ObjectSetInteger(0, "TradePanel_BG", OBJPROP_BGCOLOR, panelBgColor);
       if(&m_logPanel != NULL)
           ObjectSetInteger(0, "LogPanel_BG", OBJPROP_BGCOLOR, panelBgColor);
       if(&m_openPositionsPanel != NULL)
           ObjectSetInteger(0, "OpenPositionsPanel_BG", OBJPROP_BGCOLOR, panelBgColor);
    
       ChartRedraw();
   }
};

CGUIManager GUIManager;

#endif