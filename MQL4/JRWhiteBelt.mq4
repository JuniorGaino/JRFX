
//+------------------------------------------------------------------+
//|                                                  JRWhiteBelt.mq4 |
//|                          Copyright 2023-2024, JR Investments Ltd |
//|                                                 https://jrfx.app |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023-2024, JR Investments Ltd"
#property link      "https://jrfx.app"
#property version   "1.05"

//+------------------------------------------------------------------+
//| Parameters to Show on Robot - Defined by User                    |
//+------------------------------------------------------------------+
extern string  Copyright     = "JR Investments" ;
extern string  RobotName     = "JR White Belt" ;
extern string  Version       = "1.0.5" ;

input double   LotSize       = 0.01;
input double   Booster       = 1.15;
input double   Points        = 100;
input int      StopLoss      = 30;   // Stop loss in pips
input int      TakeProfit    = 60;   // Take profit in pips
input int      HedgeDistance = 10;   // Distance between hedge orders in pips

enum strategy_enum
  {
   P=0,     // Points
   M=1,     // Martingale
   S=2,     // Scalping
  };

input strategy_enum Robot_Strategy = P;

//+------------------------------------------------------------------+
// Define global variables
//+------------------------------------------------------------------+
double accountBalance;
int lastTradeType = 0; // 1 for buy, -1 for sell, 0 for no trade
string gSymb   = Symbol();
int lastOrder = 0;
int myOrders[100];
string myOrdersStatus[100];


//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {

   accountBalance = AccountBalance();

   Print(accountBalance);

   Print("OnInit");
   
      Alert ("OnInit");
   


   PlaceBuyOrder();
   PlaceSellOrder();


   return(INIT_SUCCEEDED);

  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {

  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+



//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int start()
  {
   accountBalance = AccountBalance();

   Print(accountBalance);

   Print("start");
 Alert ("start");
   

   PlaceBuyOrder();
   PlaceSellOrder();


   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTick()
  {
  
   string Symb   = gSymb;

   double pPrice = MarketInfo(Symb, MODE_ASK);

   
 
    int iTicket = OrderSend(Symb, OP_BUY, 0.01, Ask, 100, 0, 0, "my text", 0, 0);
    Comment("iTicket=" + iTicket,"\nPrice=" + pPrice,"\nSymbol=" + Symb, "\njrinvestments.uk","\nAlavancagem  :  1 : " + string(AccountLeverage()),"\nConta e Tipo  :  " + AccountServer(),"\nHora do Servidor  :  " + TimeToString(TimeCurrent(),TIME_SECONDS),"\nCapital Liquido  = ",AccountEquity(),"\nMargem Livre    = ",AccountFreeMargin(),"\nControle de Risco :  ","","%\n"); 
 
    //int iTicket = OrderSend(Symbol(),OP_BUY,1,1,0,0,0,"JRInvestments_Buy",123,0,Green) ;
     
 
   //PlaceBuyOrder();
   
   return;
               PlaceSellOrder();



   int iLenMyOrders =  ArraySize(myOrders);

   for(int i = 0; i < iLenMyOrders; ++i)
     {
      if(myOrders[i] != 0)
        {
         int OrderNum = myOrders[i];
         Print(OrderNum);

         if(OrderSelect(OrderNum, SELECT_BY_TICKET)==true)
           {
            if(OrderCloseTime() == 0)
              {
               Print("Ordem Aberta!!!");
              }
            else
              {
               Print("Ordem Fechada!!!");
               myOrders[i] = 0;

               PlaceBuyOrder();
               PlaceSellOrder();

               //if(myOrdersStatus[i]=="BUY")
               //{
               //    PlaceBuyOrder();
               // }
               //else
               // {
               //    PlaceSellOrder();
               // }
              }
           }


        }
     }



// Check the current number of orders
//   int currentOrders = OrdersTotal();


//if(OrderSelect(12470, SELECT_BY_TICKET)==true)
//    {
//     Print("order #12470 open price is ", OrderOpenPrice());
//     Print("order #12470 close price is ", OrderClosePrice());
//    }
//  else
//    Print("OrderSelect returned the error of ",GetLastError());




   return;

   double currentBalance = AccountBalance();
   if(currentBalance > accountBalance)
     {
      CloseAllTrades();   // Profit, close all trades

      // Place a hedge trade in the opposite direction
      if(lastTradeType == 1)
        {
         PlaceSellOrder();
        }
      else
         if(lastTradeType == -1)
           {
            PlaceBuyOrder();
           }

     }
   else
      if(currentBalance < accountBalance)
        {
         CloseAllTrades();   // Loss, close all trades

         // Place a trade in the same direction
         if(lastTradeType == 1)
           {
            PlaceBuyOrder();
           }
         else
            if(lastTradeType == -1)
              {
               PlaceSellOrder();
              }
        }
   accountBalance = currentBalance;
  }


//=====================================
// Function to place a Buy order
//=====================================
void PlaceBuyOrder()
  {

   string Symb   = gSymb;

   double pPrice = MarketInfo(Symb, MODE_ASK);

   Print("[PlaceBuyOrder]" + Symb);
   Print(pPrice);

   int ticket = OrderSend(Symb, OP_BUY, LotSize, 0, 0, 0, 0, "", 0, clrNONE);
//int ticket = OrderSend(Symb, OP_BUY, LotSize, pPrice, 0, 0, 0, "", 0, clrNONE);
   if(ticket > 0)
     {

      myOrders[lastOrder] = ticket;
      myOrdersStatus[lastOrder] = "BUY";
      lastOrder++;


      double dOpenPrice = MarketInfo(Symb, MODE_BID);
      double dOpenPrice2 = MarketInfo(Symb, MODE_ASK);
      double dOpenPrice3 = OrderOpenPrice();

      double dCalculoTP = (Points / 100000);
      double dTakeProfit = dOpenPrice2 + dCalculoTP;

      bool   Ans    = OrderModify(ticket,dOpenPrice2,0,dTakeProfit,0);//Modify it!

     }
  }

//=====================================
// Function to place a sell order
//=====================================
void PlaceSellOrder()
  {

   string Symb   = gSymb;
   double pPrice2 = MarketInfo(Symb, MODE_ASK);
   double pPrice3 = MarketInfo(Symb, MODE_BID);
   double pPrice4  = OrderOpenPrice();     // Price of the selected order

   Print("[PlaceBuyOrder]" + Symb);
   Print(pPrice2);

   int ticket = OrderSend(Symb, OP_SELL, LotSize, 0, 0, 0, 0, "", 0, clrNONE);
   if(ticket > 0)
     {

      myOrders[lastOrder] = ticket;
      myOrdersStatus[lastOrder] = "SELL";
      lastOrder++;

      double dOpenPrice = MarketInfo(Symb, MODE_BID);
      double dOpenPrice2 = MarketInfo(Symb, MODE_ASK);
      double dOpenPrice3 = OrderOpenPrice();

      double dCalculoTP = (Points / 100000);
      double dTakeProfit = dOpenPrice - dCalculoTP;

      bool   Ans    = OrderModify(ticket,dOpenPrice,0,dTakeProfit,0);//Modify it!

     }
  }




// Function to close all open trades
void CloseAllTrades()
  {
   int totalOrders = OrdersTotal();
   for(int i = 0; i < totalOrders; i++)
     {
      int iRet = OrderSelect(i, SELECT_BY_POS, MODE_TRADES);
      //OrderClose(OrderSend(Symbol(), OPPOSITE, OrderLots(), OrderClosePrice(), 3, clrNONE);
     }
  }
//+------------------------------------------------------------------+
