module MUX(
        input    wire         clk, //48MHz
        input    wire         rst, 
                    
        input    wire         top_ce, 
        input    wire[143:0]   DIN_TOP, 
                    
        output   reg          ser_0, 
        output   reg          ser_1, 
        output   reg          ser_2, 
        output   reg          ser_3,
		output   reg          ser_4, 
        output   reg          ser_5,

        
        output   reg          srclk, 
        output   reg          rclk, 
        output   wire         srclr_n, 
        output   reg          delay_psd,
        
        output   reg          rdy_top
);

   
   reg      top_ce_d;
   assign srclr_n = 1'b1;
   
   always @(negedge rst or posedge clk)
   begin: xhdl0
      reg  [7:0]n;
      reg   start;
      if (rst == 1'b0)
      begin
         n = 0;
         start = 1'b0;
         top_ce_d <= 1'b0;
         srclk <= 1'b0;
         rclk <= 1'b0;
         delay_psd <= 1'b0;
         rdy_top <= 1'b0;
      end
      else 
      begin
         top_ce_d <= top_ce;
         if (top_ce == 1'b1 & top_ce_d == 1'b0)
         begin
            n = 0;
            start = 1'b1;
            rclk <= 1'b0;
            rdy_top <= 1'b0;
            srclk <= 1'b0;
         end
         
         if (start)
         begin
            if (n == 1)begin
               ser_0 <= DIN_TOP[47];
               ser_1 <= DIN_TOP[39];
               ser_2 <= DIN_TOP[95];
               ser_3 <= DIN_TOP[87];
			   ser_4 <= DIN_TOP[143];
               ser_5 <= DIN_TOP[135];
               srclk <= 1'b0;
            end
            else if (n == 3)
               srclk <= 1'b1;
               
            else if (n == 5)begin
               ser_0 <= DIN_TOP[46];
               ser_1 <= DIN_TOP[38];
               ser_2 <= DIN_TOP[94];
               ser_3 <= DIN_TOP[86];
			   ser_4 <= DIN_TOP[142];
               ser_5 <= DIN_TOP[134];
               srclk <= 1'b0;
            end
            else if (n == 7)
               srclk <= 1'b1;
               
            else if (n == 9)begin
               ser_0 <= DIN_TOP[45];
               ser_1 <= DIN_TOP[37];
               ser_2 <= DIN_TOP[93];
               ser_3 <= DIN_TOP[85];
			   ser_4 <= DIN_TOP[141];
               ser_5 <= DIN_TOP[133];
               srclk <= 1'b0;
            end
            else if (n == 11)
               srclk <= 1'b1;     

            else if (n == 13)begin
               ser_0 <= DIN_TOP[44];
               ser_1 <= DIN_TOP[36];
               ser_2 <= DIN_TOP[92];
               ser_3 <= DIN_TOP[84];
			   ser_4 <= DIN_TOP[140];
               ser_5 <= DIN_TOP[132];
               srclk <= 1'b0;
            end
            else if (n == 15)
               srclk <= 1'b1;  

            else if (n == 17)begin
               ser_0 <= DIN_TOP[43];
               ser_1 <= DIN_TOP[35];
               ser_2 <= DIN_TOP[91];
               ser_3 <= DIN_TOP[83];
			   ser_4 <= DIN_TOP[139];
               ser_5 <= DIN_TOP[131];
               srclk <= 1'b0;
            end
            else if (n == 19)
               srclk <= 1'b1;

            else if (n == 21)begin
               ser_0 <= DIN_TOP[42];
               ser_1 <= DIN_TOP[34];
               ser_2 <= DIN_TOP[90];
               ser_3 <= DIN_TOP[82];
			   ser_4 <= DIN_TOP[138];
               ser_5 <= DIN_TOP[130];
               srclk <= 1'b0;
            end
            else if (n == 23)
               srclk <= 1'b1;

            else if (n == 25)begin
               ser_0 <= DIN_TOP[41];
               ser_1 <= DIN_TOP[33];
               ser_2 <= DIN_TOP[89];
               ser_3 <= DIN_TOP[81];
			   ser_4 <= DIN_TOP[137];
               ser_5 <= DIN_TOP[129];
               srclk <= 1'b0;
            end
            else if (n == 27)
               srclk <= 1'b1;

            else if (n == 29)begin
               ser_0 <= DIN_TOP[40];
               ser_1 <= DIN_TOP[32];
               ser_2 <= DIN_TOP[88];
               ser_3 <= DIN_TOP[80];
			   ser_4 <= DIN_TOP[136];
               ser_5 <= DIN_TOP[128];
               srclk <= 1'b0;
            end
            else if (n == 31)
               srclk <= 1'b1;

            else if (n == 33)begin
               ser_0 <= DIN_TOP[31];
               ser_1 <= DIN_TOP[23];
               ser_2 <= DIN_TOP[79];
               ser_3 <= DIN_TOP[71];
			   ser_4 <= DIN_TOP[127];
               ser_5 <= DIN_TOP[119];
               srclk <= 1'b0;
            end
            else if (n == 35)
               srclk <= 1'b1;
			   
            else if (n == 37)begin
               ser_0 <= DIN_TOP[30];
               ser_1 <= DIN_TOP[22];
               ser_2 <= DIN_TOP[78];
               ser_3 <= DIN_TOP[70];
			   ser_4 <= DIN_TOP[126];
               ser_5 <= DIN_TOP[118];
               srclk <= 1'b0;
            end
            else if (n == 39)
               srclk <= 1'b1;
			   
            else if (n == 41)begin
               ser_0 <= DIN_TOP[29];
               ser_1 <= DIN_TOP[21];
               ser_2 <= DIN_TOP[77];
               ser_3 <= DIN_TOP[69];
			   ser_4 <= DIN_TOP[125];
               ser_5 <= DIN_TOP[117];
               srclk <= 1'b0;
            end
            else if (n == 43)
               srclk <= 1'b1;

            else if (n == 45)begin
               ser_0 <= DIN_TOP[28];
               ser_1 <= DIN_TOP[20];
               ser_2 <= DIN_TOP[76];
               ser_3 <= DIN_TOP[68];
			   ser_4 <= DIN_TOP[124];
               ser_5 <= DIN_TOP[116];
               srclk <= 1'b0;
            end
            else if (n == 47)
               srclk <= 1'b1;

            else if (n == 49)begin
               ser_0 <= DIN_TOP[27];
               ser_1 <= DIN_TOP[19];
               ser_2 <= DIN_TOP[75];
               ser_3 <= DIN_TOP[67];
			   ser_4 <= DIN_TOP[123];
               ser_5 <= DIN_TOP[115];
               srclk <= 1'b0;
            end
            else if (n == 51)
               srclk <= 1'b1;

            else if (n == 53)begin
               ser_0 <= DIN_TOP[26];
               ser_1 <= DIN_TOP[18];
               ser_2 <= DIN_TOP[74];
               ser_3 <= DIN_TOP[66];
			   ser_4 <= DIN_TOP[122];
               ser_5 <= DIN_TOP[114];
               srclk <= 1'b0;
            end
            else if (n == 55)
               srclk <= 1'b1;

            else if (n == 57)begin
               ser_0 <= DIN_TOP[25];
               ser_1 <= DIN_TOP[17];
               ser_2 <= DIN_TOP[73];
               ser_3 <= DIN_TOP[65];
			   ser_4 <= DIN_TOP[121];
               ser_5 <= DIN_TOP[113];
               srclk <= 1'b0;
            end
            else if (n == 59)
               srclk <= 1'b1;

            else if (n == 61)begin
               ser_0 <= DIN_TOP[24];
               ser_1 <= DIN_TOP[16];
               ser_2 <= DIN_TOP[72];
               ser_3 <= DIN_TOP[64];
			   ser_4 <= DIN_TOP[120];
               ser_5 <= DIN_TOP[112];
               srclk <= 1'b0;
            end
            else if (n == 63)
               srclk <= 1'b1;			   

            else if (n == 65)begin
               ser_0 <= DIN_TOP[15];
               ser_1 <= DIN_TOP[7];
               ser_2 <= DIN_TOP[63];
               ser_3 <= DIN_TOP[55];
			   ser_4 <= DIN_TOP[111];
               ser_5 <= DIN_TOP[103];
               srclk <= 1'b0;
            end
            else if (n == 67)
               srclk <= 1'b1;	

            else if (n == 69)begin
               ser_0 <= DIN_TOP[14];
               ser_1 <= DIN_TOP[6];
               ser_2 <= DIN_TOP[62];
               ser_3 <= DIN_TOP[54];
			   ser_4 <= DIN_TOP[110];
               ser_5 <= DIN_TOP[102];
               srclk <= 1'b0;
            end
            else if (n == 71)
               srclk <= 1'b1;	

            else if (n == 73)begin
               ser_0 <= DIN_TOP[13];
               ser_1 <= DIN_TOP[5];
               ser_2 <= DIN_TOP[61];
               ser_3 <= DIN_TOP[53];
			   ser_4 <= DIN_TOP[109];
               ser_5 <= DIN_TOP[101];
               srclk <= 1'b0;
            end
            else if (n == 75)
               srclk <= 1'b1;	

            else if (n == 77)begin
               ser_0 <= DIN_TOP[12];
               ser_1 <= DIN_TOP[4];
               ser_2 <= DIN_TOP[60];
               ser_3 <= DIN_TOP[52];
			   ser_4 <= DIN_TOP[108];
               ser_5 <= DIN_TOP[100];
               srclk <= 1'b0;
            end
            else if (n == 79)
               srclk <= 1'b1;	
 
            else if (n == 81)begin
               ser_0 <= DIN_TOP[11];
               ser_1 <= DIN_TOP[3];
               ser_2 <= DIN_TOP[59];
               ser_3 <= DIN_TOP[51];
			   ser_4 <= DIN_TOP[107];
               ser_5 <= DIN_TOP[99];
               srclk <= 1'b0;
            end
            else if (n == 83)
               srclk <= 1'b1;	
			   
            else if (n == 85)begin
               ser_0 <= DIN_TOP[10];
               ser_1 <= DIN_TOP[2];
               ser_2 <= DIN_TOP[58];
               ser_3 <= DIN_TOP[50];
			   ser_4 <= DIN_TOP[106];
               ser_5 <= DIN_TOP[98];
               srclk <= 1'b0;
            end
            else if (n == 87)
               srclk <= 1'b1;	

            else if (n == 89)begin
               ser_0 <= DIN_TOP[9];
               ser_1 <= DIN_TOP[1];
               ser_2 <= DIN_TOP[57];
               ser_3 <= DIN_TOP[49];
			   ser_4 <= DIN_TOP[105];
               ser_5 <= DIN_TOP[97];
               srclk <= 1'b0;
            end
            else if (n == 91)
               srclk <= 1'b1;	

            else if (n == 93)begin
               ser_0 <= DIN_TOP[8];
               ser_1 <= DIN_TOP[0];
               ser_2 <= DIN_TOP[56];
               ser_3 <= DIN_TOP[48];
			   ser_4 <= DIN_TOP[104];
               ser_5 <= DIN_TOP[96];
               srclk <= 1'b0;
            end
            else if (n == 95)
               srclk <= 1'b1;				   

 
               
            else if (n == 97)
            begin
               srclk <= 1'b0;
               rclk <= 1'b1;                           
            end
            else if (n == 99)
            begin
               rclk <= 1'b0;
               delay_psd <= 1'b0;
            end
            
            else if (n == 101)
               rdy_top <= 1'b1;
            
            if (n < 103)
               n = n + 1;
            else
            begin
               rdy_top <= 1'b0;
               n = 0;
               start = 1'b0;
            end
         end
      end
   end
   
endmodule
