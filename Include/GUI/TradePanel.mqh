//+------------------------------------------------------------------+
//|                           TradePanel.mqh                         |
//+------------------------------------------------------------------+
#ifndef TRADE_PANEL_MQH
#define TRADE_PANEL_MQH

#include "GUIConstants.mqh" 
#include "PanelComponents.mqh"
#include "PanelEventHandler.mqh"
#include "PanelDataManager.mqh"
#include "PositionInfoDisplay.mqh"

class CTradePanel
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   color    m_bgcolor;

   CPanelComponents m_components;
   CPanelEventHandler m_eventHandler;
   CPanelDataManager m_dataManager;
   CPositionInfoDisplay m_infoDisplay;

   bool m_isMinimized;
   CChartButton m_btnMinimize;

public:
   CTradePanel()
   {
      m_name = "TradePanel";
      m_height = 500;
      m_width = 780;
      m_isMinimized = false;
   }

   ~CTradePanel() {}

   bool Create(const string name, const int x, const int y, int width_param_ignored, int height_ignored, const color bgcolor)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_bgcolor = bgcolor;

      if(!CreateBackground()) return false;

      m_btnMinimize.Create(m_name+"_MinimizeBtn", m_x + m_width - 30, m_y + 5, 25, 20, "[−]");
      m_btnMinimize.SetColor(clrBlack, clrLightGray, clrGray);

      m_components.Initialize(m_name, m_x, m_y, m_width, m_height, m_bgcolor);

      m_eventHandler.Initialize(&m_components, &m_dataManager);
      m_dataManager.Initialize(&m_components);
      m_infoDisplay.Initialize(&m_components);
      m_dataManager.LoadPanelData();
      AdjustPanelSize();
      return true;
   }

   void Destroy()
   {
      if(ObjectFind(0, m_name+"_BG") >= 0)
         ObjectDelete(0, m_name+"_BG");
      m_btnMinimize.Destroy();
      m_components.Cleanup();
   }

   bool CreateBackground()
   {
      if(!ObjectCreate(0, m_name+"_BG", OBJ_RECTANGLE_LABEL, 0, 0, 0))
         return false;
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, m_height);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BGCOLOR, m_bgcolor);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_SELECTABLE, false);
      return true;
   }
   
   void ApplyMinimizeState(bool shouldMinimize)
   {
      m_components.SetVisibility(!shouldMinimize);
      
      if(shouldMinimize)
      {
         ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, MINIMIZED_PANEL_HEIGHT);
         m_btnMinimize.SetText("[+]");
      }
      else
      {
         ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, m_height);
         m_btnMinimize.SetText("[−]");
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

   void UpdatePositionInfo()
   {
      if (&m_components == NULL || m_isMinimized) return;
      m_infoDisplay.UpdatePositionInfo();
   }

   void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
   {
      if (&m_components == NULL || &m_dataManager == NULL || m_isMinimized) return;
      m_eventHandler.OnChartEvent(id, lparam, dparam, sparam);
   }

   void AdjustPanelSize()
   {
      if (&m_components == NULL) return;
      m_components.AdjustPanelSize(m_name, m_x, m_y, m_height);
   }

   CPanelDataManager* GetDataManager() { return &m_dataManager; }

   bool AddTicketToFirstEmptySlot(ulong ticket)
   {
      if (&m_dataManager == NULL) return false;
      return m_dataManager.SetTicketInFirstEmptySlot(ticket);
   }
};

#endif