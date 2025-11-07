//+------------------------------------------------------------------+
//|                             LogPanel.mqh                         |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef LOG_PANEL_MQH
#define LOG_PANEL_MQH

#include "GUIConstants.mqh" 
#include "GUIControls.mqh"

struct LogMessage
{
   string text;
   datetime time;
};

class CLogPanel
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   color    m_bgcolor;
   
   CChartLabel m_lblTitle;
   CChartLabel m_lblLog[5];
   
   LogMessage m_logMessages[10];
   int m_logCount;

   bool m_isMinimized;
   CChartButton m_btnMinimize;
   
public:
   CLogPanel() 
   {
      m_name = "LogPanel";
      m_logCount = 0;
      m_isMinimized = false;
   }
   
   ~CLogPanel() { Destroy(); }
   
   bool Create(const string name, const int x, const int y, const int width, const int height, const color bgcolor)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_width = width; m_height = height;
      m_bgcolor = bgcolor;
      
      ObjectCreate(0, m_name+"_BG", OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_YSIZE, m_height);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BGCOLOR, m_bgcolor);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_name+"_BG", OBJPROP_SELECTABLE, false);
      
      m_lblTitle.Create(m_name+"_Title", m_x+10, m_y+10, 300, 20, "로그 메시지");
      m_lblTitle.SetColor(clrNavy);
      m_lblTitle.SetFontSize(10);
      
      m_btnMinimize.Create(m_name+"_MinimizeBtn", m_x + m_width - 30, m_y + 5, 25, 20, "[−]");
      m_btnMinimize.SetColor(clrBlack, clrLightGray, clrGray);

      for(int i=0; i<5; i++)
      {
         m_lblLog[i].Create(m_name+"_Log_"+IntegerToString(i), m_x+10, m_y+35+i*20, m_width-20, 20, "");
         m_lblLog[i].SetColor(clrNONE);
         m_lblLog[i].SetFontSize(9);
         ObjectSetString(0, m_lblLog[i].GetName(), OBJPROP_TEXT, "");
         ObjectSetInteger(0, m_lblLog[i].GetName(), OBJPROP_COLOR, clrNONE);
      }
      
      ChartRedraw();
      return true;
   }
   
   void Destroy()
   {
      ObjectDelete(0, m_name+"_BG");
      m_lblTitle.Destroy();
      m_btnMinimize.Destroy();
      
      for(int i=0; i<5; i++)
      {
         m_lblLog[i].Destroy();
      }
      
      ChartRedraw();
   }
   
   void AddMessage(const string message)
   {
      for(int i=9; i>0; i--)
      {
         m_logMessages[i] = m_logMessages[i-1];
      }
      m_logMessages[0].text = message;
      m_logMessages[0].time = TimeCurrent();
      
      if(m_logCount < 10)
         m_logCount++;
      
      UpdateLogDisplay();
   }
   
   void UpdateLogDisplay()
   {
      if(m_isMinimized) return;
      
      MqlDateTime dt;
      string timeStr;
      
      for(int i=0; i<5; i++)
      {
         m_lblLog[i].SetText("");
         ObjectSetInteger(0, m_lblLog[i].GetName(), OBJPROP_COLOR, clrNONE);
      }

      for(int i=0; i < m_logCount && i < 5; i++)
      {
         TimeToStruct(m_logMessages[i].time, dt);
         timeStr = StringFormat("[%02d:%02d:%02d] ", dt.hour, dt.min, dt.sec);
         m_lblLog[i].SetText(timeStr + m_logMessages[i].text);
         ObjectSetInteger(0, m_lblLog[i].GetName(), OBJPROP_COLOR, clrBlack);
      }
      
      ChartRedraw();
   }
   
   void ApplyMinimizeState(bool shouldMinimize)
   {
      for(int i=0; i<5; i++)
      {
         m_lblLog[i].SetVisible(!shouldMinimize);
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
         UpdateLogDisplay();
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
      if(m_isMinimized)
         return MINIMIZED_PANEL_HEIGHT;
      else
         return m_height;
   }
   
   void MovePanel(int newX, int newY)
   {
      int dx = newX - m_x;
      int dy = newY - m_y;
      
      if(dx == 0 && dy == 0) return;

      m_x = newX;
      m_y = newY;
      
      string obj_names[] = {m_name+"_BG", m_lblTitle.GetName(), m_btnMinimize.GetName()};
      for(int i=0; i<ArraySize(obj_names); i++)
      {
         ObjectSetInteger(0, obj_names[i], OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, obj_names[i], OBJPROP_XDISTANCE) + dx);
         ObjectSetInteger(0, obj_names[i], OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, obj_names[i], OBJPROP_YDISTANCE) + dy);
      }
      for(int i=0; i<5; i++)
      {
         ObjectSetInteger(0, m_lblLog[i].GetName(), OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, m_lblLog[i].GetName(), OBJPROP_XDISTANCE) + dx);
         ObjectSetInteger(0, m_lblLog[i].GetName(), OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, m_lblLog[i].GetName(), OBJPROP_YDISTANCE) + dy);
      }
   }
};

#endif