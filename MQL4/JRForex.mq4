//+------------------------------------------------------------------+
//|                                                      JRForex.mq4 |
//|                                  Copyright 1999-2020, Visual Net |
//|                                                https://vnsoft.es |
//+------------------------------------------------------------------+
#property copyright "Copyright 1999-2020, Visual Net"
#property link      "https://www.vnsoft.es"
#property version   "1.00"
#property strict
#property description "Check Commands for Visual Net Automation"
#property show_inputs

#include <JAson.mqh>
#include <WinUser32.mqh>
#import "user32.dll"
int GetParent(int hWnd);
int SendMessageA(int hWnd, int Msg, int wParam, int lParam);

int GetAncestor (int hwnd, int gaFlags);
#import


//--- input parameters
//input int      Input1;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- create timer
   EventSetTimer(10);
   writeToLog("[OnInit]");
 
   string AccountNumber = IntegerToString(AccountNumber());
 
   writeToLog("[OnInit]" + AccountName() + " - "  + AccountNumber);
   
   //writeToLog(AccountNumber);
   
    
//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
    writeToLog("[OnDeinit]");
    EventKillTimer();
   
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {

   
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
{
     CheckAutoTrading();
}
//+------------------------------------------------------------------+

void CheckAutoTrading()
{
    string strValue = CheckWebService();
    bool bAutoTrading = IsTradeAllowed();
    
    Alert("Database=" + strValue + " / BotaoAutoTrading=" + bAutoTrading);
    
    if(strValue=="0" && bAutoTrading == True)     //DESLIGA SE ESTIVER LIGADO
    {
       int main = GetAncestor(WindowHandle(Symbol(), Period()), 2/*GA_ROOT*/);
       PostMessageA(main, 0x0111,  33020, 0 ) ;  
       Alert("Desligou!");
    }
    
    if(strValue=="1" && bAutoTrading == False )    //LIGA SE ESTIVER DESLIGADO
    {
       int main = GetAncestor(WindowHandle(Symbol(), Period()), 2/*GA_ROOT*/);
       PostMessageA(main, 0x0111,  33020, 0 ) ;  
        Alert("Ligou!");
    }
    
    //if(IsTradeAllowed())
    //{  
    //   MessageBox("Ligado","AutoTrading");
    //}
    //else 
    //{  
    //   MessageBox("Desligado","AutoTrading");
    //}  
}


//+------------------------------------------------------------------+
//| Logging Functions                                                |
//+------------------------------------------------------------------+
void writeToLog(string message)
{
   if (!IsOptimization())
   {
      // Open file for logging information...
      string foldername = "VisualNet\\";
      string filepath = foldername + "JRForex.txt";

      int filehandle = FileOpen(filepath, FILE_WRITE | FILE_READ | FILE_TXT);
      if(filehandle == INVALID_HANDLE)
      {
         fileOpenError(filepath);
      }
      else
      {  
         // Append to the end of the file...
         FileSeek(filehandle, 0, SEEK_END);
         FileWrite(filehandle, (string)TimeLocal() + ": " + message);
                   
         FileFlush(filehandle);
   	   FileClose(filehandle);
      }
   }
}

//+------------------------------------------------------------------+
//| Report file open error...                                        |
//+------------------------------------------------------------------+
void fileOpenError(string filepath)
{
   string message = StringFormat("Failed to open %s file, Error code = %d", filepath, GetLastError());
   PrintFormat(message);
}

string CheckWebService()
{
   writeToLog("[CheckWebService]");
   
   string cookie=NULL,headers;
   char post[],result[];
   int res;
   string resultString=NULL;
   string AccountNumber = IntegerToString(AccountNumber());
   string strRet = "";

//--- to enable access to the server, you should add URL example: "https://www.google.com/finance"
//--- in the list of allowed URLs (Main Menu->Tools->Options, tab "Expert Advisors"):
   string visualnet_url="http://visualnet-001-site1.itempurl.com/forexapi/api.asmx/AccountIDStatus?id=" + AccountNumber ;

//--- Reset the last error code
   ResetLastError();

//--- Loading a html page from Google Finance
   int timeout=5000; //--- Timeout below 1000 (1 sec.) is not enough for slow Internet connection
   res=WebRequest("GET",visualnet_url,cookie,NULL,timeout,post,0,result,headers);
   
//--- Checking errors
   if(res==-1)
   {
      writeToLog("[CheckWebService]Error");
   }
   else 
   {
      resultString = CharArrayToString(result);
      writeToLog(resultString);
      
      //---- PARSING JSON RESPONSE ----
      CJAVal json;
      json.Deserialize(resultString);
      //Alert(json["AutoTrading"].ToStr());
      strRet = json["AutoTrading"].ToStr();
   }
   
   return strRet;

}
