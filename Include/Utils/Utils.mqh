//+------------------------------------------------------------------+
//|                              Utils.mqh                           |
//|                        Copyright 2023, Your Name/Company         |
//+------------------------------------------------------------------+
#ifndef UTILS_MQH
#define UTILS_MQH

// PartialTP_Manager_EA.mq5에서 구현된 함수를 가져옵니다
#import "PartialTP_Manager_EA.ex5"
   void PrintMessage(string message);
#import


//+------------------------------------------------------------------+
//| 숫자를 문자열로 변환 (소수점 자릿수 지정)                        |
//+------------------------------------------------------------------+
string DoubleToStrWithPrecision(double value, int digits)
{
   return DoubleToString(value, digits);
}

//+------------------------------------------------------------------+
//| 포지션 타입을 문자열로 변환                                      |
//+------------------------------------------------------------------+
string PositionTypeToString(ENUM_POSITION_TYPE type)
{
   switch(type)
   {
      case POSITION_TYPE_BUY: return "매수";
      case POSITION_TYPE_SELL: return "매도";
      default: return "알 수 없음";
   }
}

//+------------------------------------------------------------------+
//| 현재 시간을 포맷팅된 문자열로 반환                               |
//+------------------------------------------------------------------+
string GetFormattedTime()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   return StringFormat("%04d-%02d-%02d %02d:%02d:%02d", 
                       dt.year, dt.mon, dt.day, 
                       dt.hour, dt.min, dt.sec);
}

//+------------------------------------------------------------------+
//| 오류 코드를 문자열로 변환                                        |
//+------------------------------------------------------------------+
string GetErrorDescription(int errorCode)
{
   switch(errorCode)
   {
      case 0: return "성공";
      case 4051: return "잘못된 함수 파라미터";
      case 4062: return "배열 크기 초과";
      case 4108: return "거래 함수 실패";
      case 4200: return "오브젝트가 이미 존재함";
      case 4201: return "알 수 없는 오브젝트 속성";
      case 4202: return "오브젝트가 존재하지 않음";
      case 4203: return "알 수 없는 오브젝트 타입";
      case 10007: return "잘못된 가격";
      case 10013: return "잘못된 거래 볼륨";
      case 10014: return "잘못된 거래 만료 시간";
      case 10016: return "자동 거래 비활성화됨";
      case 10018: return "거래 비활성화됨";
      case 10019: return "주문 수 제한 초과";
      case 10021: return "주문 변경 거부됨";
      case 10027: return "자동 거래 비활성화됨";
      default: return "알 수 없는 오류: " + IntegerToString(errorCode);
   }
}

//+------------------------------------------------------------------+
//| 주문 타입을 문자열로 변환                                        |
//+------------------------------------------------------------------+
string OrderTypeToString(ENUM_ORDER_TYPE type)
{
   switch(type)
   {
      case ORDER_TYPE_BUY: return "Buy";
      case ORDER_TYPE_SELL: return "Sell";
      case ORDER_TYPE_BUY_LIMIT: return "Buy Limit";
      case ORDER_TYPE_SELL_LIMIT: return "Sell Limit";
      case ORDER_TYPE_BUY_STOP: return "Buy Stop";
      case ORDER_TYPE_SELL_STOP: return "Sell Stop";
      case ORDER_TYPE_BUY_STOP_LIMIT: return "Buy StopLimit";
      case ORDER_TYPE_SELL_STOP_LIMIT: return "Sell StopLimit";
      case ORDER_TYPE_CLOSE_BY: return "Close By";
      default: return "Unknown Order (" + IntegerToString(type) + ")";
   }
}

//+------------------------------------------------------------------+
//| 주문 상태를 문자열로 변환                                        |
//+------------------------------------------------------------------+
string OrderStatusToString(ENUM_ORDER_STATE status)
{
    switch(status)
    {
        case ORDER_STATE_STARTED:       return "Started";        // 주문이 접수되었음
        case ORDER_STATE_PLACED:        return "Placed";         // 주문이 거래 시스템에 입력되었음
        case ORDER_STATE_CANCELED:      return "Canceled";       // 주문이 클라이언트에 의해 취소됨 (MQL5는 'CANCELED')
        case ORDER_STATE_PARTIAL:       return "Partially Filled"; // 주문이 부분적으로 체결됨
        case ORDER_STATE_FILLED:        return "Filled";         // 주문이 완전히 체결됨
        case ORDER_STATE_REJECTED:      return "Rejected";       // 주문이 거래 시스템에 의해 거부됨
        case ORDER_STATE_EXPIRED:       return "Expired";        // 주문이 만료됨
        case ORDER_STATE_REQUEST_ADD:   return "Request Add";    // 주문 추가 요청 (내부 상태)
        case ORDER_STATE_REQUEST_MODIFY:return "Request Modify"; // 주문 수정 요청 (내부 상태)
        case ORDER_STATE_REQUEST_CANCEL:return "Request Cancel"; // 주문 취소 요청 (내부 상태)
        default: return "Unknown Status (" + IntegerToString(status) + ")";
    }
}

#endif