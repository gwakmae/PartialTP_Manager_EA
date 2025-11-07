//+------------------------------------------------------------------+
//|                           PriceLevels.mqh                        |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef PRICE_LEVELS_MQH
#define PRICE_LEVELS_MQH

#include "../Core/PositionTracker.mqh"
#include "../Utils/Utils.mqh"

//+------------------------------------------------------------------+
//| 가격 레벨 생성 함수                                              |
//+------------------------------------------------------------------+
void CreatePriceLevel(string name, double price, color clr, int width = 1, ENUM_LINE_STYLE style = STYLE_SOLID)
{
   if(price <= 0) return;
   
   ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_ZORDER, 0);
}

//+------------------------------------------------------------------+
//| 모든 가격 레벨 업데이트                                          |
//+------------------------------------------------------------------+
void UpdateAllPriceLevels()
{
   RemoveAllPriceLevels(); // 기존 레벨 모두 제거
   
   for(int i=0; i<ArraySize(managedStates); i++)
   {
      // original_input_ticket을 기준으로 객체 이름 생성
      string line_id_base = "PriceLevel_" + IntegerToString(managedStates[i].original_input_ticket) + "_";
      
      // TP1 레벨 (주문 상태에서는 의미 없지만, 체결 후를 위해 설정값 기준으로 그림)
      if(managedStates[i].tp1_price > 0 && managedStates[i].tp1_lots > 0 && !managedStates[i].tp1_triggered)
      {
         CreatePriceLevel(line_id_base + "TP1", managedStates[i].tp1_price, InpTP1Color, 1, STYLE_DASH);
      }
      // TP2 레벨
      if(managedStates[i].tp2_price > 0 && managedStates[i].tp2_lots > 0 && !managedStates[i].tp2_triggered)
      {
         CreatePriceLevel(line_id_base + "TP2", managedStates[i].tp2_price, InpTP2Color, 1, STYLE_DASH);
      }
      // TP3 레벨 (주문 상태에서는 주문의 TP, 포지션 상태에서는 포지션의 TP)
      if(managedStates[i].tp3_price > 0 && !managedStates[i].tp3_triggered)
      {
         CreatePriceLevel(line_id_base + "TP3", managedStates[i].tp3_price, InpTP3Color, 1, STYLE_DASH);
      }
      // SL 레벨
      if(managedStates[i].sl_price > 0 && !managedStates[i].sl_triggered)
      {
         CreatePriceLevel(line_id_base + "SL", managedStates[i].sl_price, InpSLColor, 1, STYLE_DASH);
      }
   }
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| 모든 가격 레벨 제거                                              |
//+------------------------------------------------------------------+
void RemoveAllPriceLevels()
{
   for(int i=ObjectsTotal(0, 0, OBJ_HLINE)-1; i>=0; i--)
   {
      string name = ObjectName(0, i, 0, OBJ_HLINE);
      if(StringFind(name, "PriceLevel_") == 0)
      {
         ObjectDelete(0, name);
      }
   }
   
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| 가격 레벨 드래그 이벤트 처리 (bool 반환으로 수정)                |
//+------------------------------------------------------------------+
bool HandlePriceLevelDrag(const string& name)
{
   if(StringFind(name, "PriceLevel_") != 0) return false;

   double price = ObjectGetDouble(0, name, OBJPROP_PRICE);

   string parts[];
   StringSplit(name, '_', parts);

   if(ArraySize(parts) < 3) return false;

   ulong ticket_from_obj_name = (ulong)StringToInteger(parts[1]);
   string levelType = parts[2];
   bool changed = false;

   for(int i=0; i<ArraySize(managedStates); i++)
   {
      if(managedStates[i].original_input_ticket == ticket_from_obj_name)
      {
         if(levelType == "TP1") managedStates[i].tp1_price = price;
         else if(levelType == "TP2") managedStates[i].tp2_price = price;
         else if(levelType == "TP3") managedStates[i].tp3_price = price;
         else if(levelType == "SL") managedStates[i].sl_price = price;
         else return false;

         PrintMessage(StringFormat("%s 가격 업데이트 (드래그): 입력 티켓 #%d, 새 가격: %s",
                                    levelType, ticket_from_obj_name, DoubleToString(price, _Digits)));

         for(int j=1; j<=MAX_TICKETS_INPUT; j++)
         {
            if(g_tickets[j] == ticket_from_obj_name)
            {
               if(levelType == "TP1") g_tp1_prices[j] = price;
               else if(levelType == "TP2") g_tp2_prices[j] = price;
               else if(levelType == "TP3") g_tp3_prices[j] = price;
               else if(levelType == "SL") g_sl_prices[j] = price;

               SaveSettings();
               changed = true; // 변경되었음을 표시
               break;
            }
         }
         break;
      }
   }
   return changed;
}

#endif