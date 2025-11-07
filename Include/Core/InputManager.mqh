//+------------------------------------------------------------------+
//|                           InputManager.mqh                       |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef INPUT_MANAGER_MQH
#define INPUT_MANAGER_MQH

//--- EA 기본 설정 ---
input group "EA 기본 설정"
input bool   InpUseTimer        = false;   // 타이머 사용 (true: OnTimer, false: OnTick)
input int    InpTimerIntervalSec= 1;      // 타이머 간격 (초, Use Timer가 true일 때 적용)
input int    InpRefreshRate     = 1000;   // GUI 업데이트 주기(ms)
input color  InpPanelColor      = clrWhiteSmoke;  // 패널 배경색
input bool   InpShowPanel       = true;   // 패널 표시 여부
input bool   InpShowPriceLevels = true;   // 가격 레벨 표시 여부
input color  InpTP1Color        = clrGreen;       // TP1 라인 색상
input color  InpTP2Color        = clrBlue;        // TP2 라인 색상
input color  InpTP3Color        = clrPurple;      // TP3 라인 색상
input color  InpSLColor         = clrRed;         // SL 라인 색상
input ulong  InpMagicNumber     = 0;      // 매직 넘버 (0 = 모든 포지션)

//--- 전역 변수 (Helper Arrays)
ulong  g_tickets[6]; // 인덱스 0은 사용 안함, 1~5 사용
double g_tp1_prices[6];
double g_tp1_lots[6];
double g_tp2_prices[6];
double g_tp2_lots[6];
double g_tp3_prices[6];
double g_sl_prices[6];
bool g_tp3_is_limit[6]; // true: LIMIT, false: BID 터치
bool g_sl_is_limit[6];  // true: LIMIT, false: BID 터치


#define MAX_TICKETS_INPUT 5

//+------------------------------------------------------------------+
//| 입력 초기화 함수                                                 |
//+------------------------------------------------------------------+
void InitInputs()
{
   // 초기화 (모든 값을 0으로 설정)
   for(int i=0; i<=MAX_TICKETS_INPUT; i++)
   {
      g_tickets[i] = 0;
      g_tp1_prices[i] = 0;
      g_tp1_lots[i] = 0;
      g_tp2_prices[i] = 0;
      g_tp2_lots[i] = 0;
      g_tp3_prices[i] = 0;
      g_sl_prices[i] = 0;
   }

   // 청산 방식 초기화 (기본값: LIMIT)
   for(int i=0; i<=MAX_TICKETS_INPUT; i++)
   {
      g_tp3_is_limit[i] = true;
      g_sl_is_limit[i] = true;
   }
}

#endif
