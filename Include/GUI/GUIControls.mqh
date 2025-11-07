//+------------------------------------------------------------------+
//|                           GUIControls.mqh                        |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef GUI_CONTROLS_MQH
#define GUI_CONTROLS_MQH

//--- 차트 라벨 클래스
class CChartLabel
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   string   m_text;
   color    m_color;
   int      m_fontSize;
   
public:
   CChartLabel()
   {
      m_name = "";
      m_color = clrBlack;
      m_fontSize = 10;
   }
   
   ~CChartLabel()
   {
      Destroy();
   }
   
   bool Create(const string name, const int x, const int y, const int width, const int height, const string text)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_width = width; m_height = height;
      m_text = text;
      
      ObjectCreate(0, m_name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, m_name, OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name, OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      
      if(text == "" || text == " ")
      {
         ObjectSetString(0, m_name, OBJPROP_TEXT, "");
         ObjectSetInteger(0, m_name, OBJPROP_COLOR, clrNONE);
      }
      else
      {
         ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
         ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_color);
      }
      
      ObjectSetInteger(0, m_name, OBJPROP_FONTSIZE, m_fontSize);
      ObjectSetInteger(0, m_name, OBJPROP_SELECTABLE, false);
      
      return true;
   }
   
   void Destroy()
   {
      if(m_name != "")
         ObjectDelete(0, m_name);
   }
   
   void SetText(const string text)
   {
      m_text = text;
      ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
   }
   
   string GetText()
   {
      return m_text;
   }
   
   void SetColor(const color clr)
   {
      m_color = clr;
      ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_color);
   }
   
   void SetFontSize(const int size)
   {
      m_fontSize = size;
      ObjectSetInteger(0, m_name, OBJPROP_FONTSIZE, m_fontSize);
   }

   string GetName() const { return m_name; }
   
   void SetVisible(bool visible)
   {
      long mask = visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
      ObjectSetInteger(0, m_name, OBJPROP_TIMEFRAMES, mask);
   }
};

//--- 차트 버튼 클래스
class CChartButton
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   string   m_text;
   color    m_textColor;
   color    m_bgColor;
   color    m_borderColor;
   
public:
   CChartButton()
   {
      m_name = "";
      m_textColor = clrBlack;
      m_bgColor = clrLightGray;
      m_borderColor = clrGray;
   }
   
   ~CChartButton()
   {
      Destroy();
   }
   
   bool Create(const string name, const int x, const int y, const int width, const int height, const string text)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_width = width; m_height = height;
      m_text = text;
      
      ObjectCreate(0, m_name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, m_name, OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name, OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name, OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, m_name, OBJPROP_YSIZE, m_height);
      ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
      ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, m_name, OBJPROP_BGCOLOR, m_bgColor);
      ObjectSetInteger(0, m_name, OBJPROP_BORDER_COLOR, m_borderColor);
      ObjectSetInteger(0, m_name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, m_name, OBJPROP_SELECTABLE, false);
      
      return true;
   }
   
   void Destroy()
   {
      if(m_name != "")
         ObjectDelete(0, m_name);
   }
   
   void SetText(const string text)
   {
      m_text = text;
      ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
   }
   
   string GetText()
   {
      return m_text;
   }
   
   void SetColor(const color textColor, const color bgColor, const color borderColor)
   {
      m_textColor = textColor;
      m_bgColor = bgColor;
      m_borderColor = borderColor;
      
      ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, m_name, OBJPROP_BGCOLOR, m_bgColor);
      ObjectSetInteger(0, m_name, OBJPROP_BORDER_COLOR, m_borderColor);
   }
   
   string GetName() const { return m_name; }

   void SetVisible(bool visible)
   {
      long mask = visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
      ObjectSetInteger(0, m_name, OBJPROP_TIMEFRAMES, mask);
   }
};

//--- 차트 편집 필드 클래스
class CChartEdit
{
private:
   string   m_name;
   int      m_x, m_y;
   int      m_width, m_height;
   string   m_text;
   color    m_textColor;
   color    m_bgColor;
   color    m_borderColor;
   
public:
   CChartEdit()
   {
      m_name = "";
      m_textColor = clrBlack;
      m_bgColor = clrWhite;
      m_borderColor = clrGray;
   }
   
   ~CChartEdit()
   {
      Destroy();
   }
   
   bool Create(const string name, const int x, const int y, const int width, const int height, const string text)
   {
      m_name = name;
      m_x = x; m_y = y;
      m_width = width; m_height = height;
      m_text = text;
      
      ObjectCreate(0, m_name, OBJ_EDIT, 0, 0, 0);
      ObjectSetInteger(0, m_name, OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, m_name, OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, m_name, OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, m_name, OBJPROP_YSIZE, m_height);
      ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
      ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, m_name, OBJPROP_BGCOLOR, m_bgColor);
      ObjectSetInteger(0, m_name, OBJPROP_BORDER_COLOR, m_borderColor);
      ObjectSetInteger(0, m_name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_name, OBJPROP_ALIGN, ALIGN_CENTER);
      ObjectSetInteger(0, m_name, OBJPROP_FONTSIZE, 10);
      ObjectSetInteger(0, m_name, OBJPROP_SELECTABLE, false);
      
      return true;
   }
   
   void Destroy()
   {
      if(m_name != "")
         ObjectDelete(0, m_name);
   }
   
   void SetText(const string text)
   {
      m_text = text;
      ObjectSetString(0, m_name, OBJPROP_TEXT, m_text);
   }
   
   string GetText()
   {
      return ObjectGetString(0, m_name, OBJPROP_TEXT);
   }
   
   void SetColor(const color textColor, const color bgColor, const color borderColor)
   {
      m_textColor = textColor;
      m_bgColor = bgColor;
      m_borderColor = borderColor;
      
      ObjectSetInteger(0, m_name, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, m_name, OBJPROP_BGCOLOR, m_bgColor);
      ObjectSetInteger(0, m_name, OBJPROP_BORDER_COLOR, m_borderColor);
   }

   string GetName() const { return m_name; }

   void SetVisible(bool visible)
   {
      long mask = visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
      ObjectSetInteger(0, m_name, OBJPROP_TIMEFRAMES, mask);
   }
};

#endif