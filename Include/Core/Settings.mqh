//+------------------------------------------------------------------+
//|                              Settings.mqh                        |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef SETTINGS_MQH
#define SETTINGS_MQH

#include "InputManager.mqh"

//+------------------------------------------------------------------+
//| 설정 파일에서 데이터 로드                                        |
//+------------------------------------------------------------------+
bool LoadSettings()
{
   string filename = "PartialTPManager_Settings.bin";
   int fileHandle = FileOpen(filename, FILE_READ|FILE_BIN);
   if(fileHandle == INVALID_HANDLE)
   {
      Print("설정 파일을 열 수 없습니다: ", filename);
      return false;
   }
   
   // 파일에서 데이터 읽기
   for(int i=1; i<=MAX_TICKETS_INPUT; i++)
   {
      g_tickets[i] = FileReadLong(fileHandle);
      g_tp1_prices[i] = FileReadDouble(fileHandle);
      g_tp1_lots[i] = FileReadDouble(fileHandle);
      g_tp2_prices[i] = FileReadDouble(fileHandle);
      g_tp2_lots[i] = FileReadDouble(fileHandle);
      g_tp3_prices[i] = FileReadDouble(fileHandle);
      g_sl_prices[i] = FileReadDouble(fileHandle);
   }
   
   // 청산 방식 읽기 (불리언 대신 정수 사용)
   for(int i=1; i<=MAX_TICKETS_INPUT; i++)
   {
      g_tp3_is_limit[i] = (bool)FileReadInteger(fileHandle);
      g_sl_is_limit[i] = (bool)FileReadInteger(fileHandle);
   }
   
   FileClose(fileHandle);
   return true;
}

//+------------------------------------------------------------------+
//| 설정 파일에 데이터 저장                                          |
//+------------------------------------------------------------------+
bool SaveSettings()
{
   string filename = "PartialTPManager_Settings.bin";
   int fileHandle = FileOpen(filename, FILE_WRITE|FILE_BIN);
   if(fileHandle == INVALID_HANDLE)
   {
      Print("설정 파일을 생성할 수 없습니다: ", filename);
      return false;
   }
   
   // 파일에 데이터 쓰기
   for(int i=1; i<=MAX_TICKETS_INPUT; i++)
   {
      FileWriteLong(fileHandle, g_tickets[i]);
      FileWriteDouble(fileHandle, g_tp1_prices[i]);
      FileWriteDouble(fileHandle, g_tp1_lots[i]);
      FileWriteDouble(fileHandle, g_tp2_prices[i]);
      FileWriteDouble(fileHandle, g_tp2_lots[i]);
      FileWriteDouble(fileHandle, g_tp3_prices[i]);
      FileWriteDouble(fileHandle, g_sl_prices[i]);
   }
   
   // 청산 방식 저장 (불리언 대신 정수 사용)
   for(int i=1; i<=MAX_TICKETS_INPUT; i++)
   {
      FileWriteInteger(fileHandle, (int)g_tp3_is_limit[i]);
      FileWriteInteger(fileHandle, (int)g_sl_is_limit[i]);
   }
   
   FileClose(fileHandle);
   return true;
}

#endif