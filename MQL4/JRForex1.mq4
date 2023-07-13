//+------------------------------------------------------------------+
//|                                                      JRForex.mq4 |
//|                                  Copyright 1999-2020, Visual Net |
//|                                                https://vnsoft.es |
//+------------------------------------------------------------------+
#property copyright "Copyright 1999-2020, Visual Net"
#property link      "https://www.vnsoft.es"
#property version   "2.00"
#property strict
#property description "Check Commands for Visual Net Automation"
#property show_inputs

#include <JAson.mqh>
#include <Slack.mqh>
#include <WinUser32.mqh>
#include <stdlib.mqh>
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
    
    //Alert("Database=" + strValue + " / BotaoAutoTrading=" + bAutoTrading);
    
    if(strValue=="0" && bAutoTrading == True)     //DESLIGA SE ESTIVER LIGADO
    {
       int main = GetAncestor(WindowHandle(Symbol(), Period()), 2/*GA_ROOT*/);
       PostMessageA(main, 0x0111,  33020, 0 ) ;  
       //Alert("Desligou!");
    }
    
    if(strValue=="1" && bAutoTrading == False )    //LIGA SE ESTIVER DESLIGADO
    {
       int main = GetAncestor(WindowHandle(Symbol(), Period()), 2/*GA_ROOT*/);
       PostMessageA(main, 0x0111,  33020, 0 ) ;  
        //Alert("Ligou!");
    }
    
    //logb(" blank log "); // no information added 
    //log(100); // adds symbol and file information
    //Comment ("Trading has been stopped as requested - wrong time of day");
                  
    printf("ACCOUNT_BALANCE =  %G",AccountInfoDouble(ACCOUNT_BALANCE));
    printf("ACCOUNT_CREDIT =  %G",AccountInfoDouble(ACCOUNT_CREDIT));
    printf("ACCOUNT_PROFIT =  %G",AccountInfoDouble(ACCOUNT_PROFIT));
    printf("ACCOUNT_EQUITY =  %G",AccountInfoDouble(ACCOUNT_EQUITY));
    printf("ACCOUNT_MARGIN =  %G",AccountInfoDouble(ACCOUNT_MARGIN));
    printf("ACCOUNT_MARGIN_FREE =  %G",AccountInfoDouble(ACCOUNT_FREEMARGIN));
    printf("ACCOUNT_MARGIN_LEVEL =  %G",AccountInfoDouble(ACCOUNT_MARGIN_LEVEL));
    printf("ACCOUNT_MARGIN_SO_CALL = %G",AccountInfoDouble(ACCOUNT_MARGIN_SO_CALL));
    printf("ACCOUNT_MARGIN_SO_SO = %G",AccountInfoDouble(ACCOUNT_MARGIN_SO_SO));
    
    
    string strDetail = "Balance: " + AccountInfoDouble(ACCOUNT_BALANCE) + ", Margin: " + AccountInfoDouble(ACCOUNT_FREEMARGIN) + ", Profit: " + AccountInfoDouble(ACCOUNT_PROFIT); 
    
   Slack::setAPIKey("xoxp-213904531233-213785442832-216367434919-194a9d417e2d3aa677792c987141e60e");
   //Slack::send(strDetail, "alerts");
 //Slack::send(strDetail, "investment");
  printf(strDetail);
   
   
    //string url = "https://slack.com/api/chat.postMessage";
    //string response;
   
   // Web::addParameter("token", "xoxp-213904531233-213785442832-216367434919-194a9d417e2d3aa677792c987141e60e");
   // Web::addParameter("channel", "alerts");
   // Web::addParameter("text", "yrdyr");
   
   // Web::get(url, response);
   
   //return(StringFind(response, "\"ok\":true", 0) != -1);
    
   //  printf(response);
   
    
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

void SendSlack()
{
     writeToLog("[SendSlack]");
     string slack_url="https://slack.com/api/chat.postMessage?token=xoxp-213904531233-213785442832-216367434919-194a9d417e2d3aa677792c987141e60e&channel=%23alerts&text=nononononon&username=FOREX&pretty=1";

   //--- Reset the last error code
     ResetLastError();
 
     string cookie=NULL,headers;
     char post[],result[];
     int timeout=8000; //--- Timeout below 1000 (1 sec.) is not enough for slow Internet connection
     int res;
     res=WebRequest("GET",slack_url,cookie,NULL,timeout,post,0,result,headers);
     
     if(res==-1)
     {
        writeToLog("[SendSlack]Error");
        Print("Error in WebRequest. Error code  =",GetLastError());
      //--- Perhaps the URL is not listed, display a message about the necessity to add the address
        MessageBox("Add the address '"+slack_url+"' to the list of allowed URLs on tab 'Expert Advisors'","Error",MB_ICONINFORMATION);
     }
     
       //Print(ErrorDescription(GetLastError()));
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
