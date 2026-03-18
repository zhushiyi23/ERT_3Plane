module PSD
#(
    parameter Idle_Time = 19'd160 //采样前等待时间，采用计数器的方式t=n*125（ns),等待测量信号稳定后采样，时间略大于C/V+滤波电路稳定时间即可
)
(
        input wire         clk          , 
        input wire         rst          , 
        
        input wire         delay_psd    ,
        input wire         top_ce       , 
        input wire[3:0]    top_din      , 
        
        input wire[13:0]   top_ad_din   , 
        
        input wire[13:0]   dds_din_sin  , 
        input wire[13:0]   dds_din_cos  , 
      
        output wire[63:0]  dout_mem     , 
        output reg         rdy_mem
);


   integer       Cnt_PSD;
   
   wire [13:0]   din_PSD;
   
   reg           top_ce_d;
   reg           delay_psd_d;
   
   reg           Ce_PSD;
   reg           Sclr_PSD;
   reg           R_tvalid;
   reg           I_tvalid;
   wire          tvalid_R;
   wire          tvalid_I;
   wire [27:0]   dout_mul_R;
   wire [27:0]   dout_mul_I;
   wire [43:0]   dout_acc_R;
   wire [43:0]   dout_acc_I;
   reg [47:0]    din_flo_R;
   reg [47:0]    din_flo_I;
   wire [31:0]   dout_flo_R;
   wire [31:0]   dout_flo_I;
   
   
   multiplier_r_psd INST_multiplier_r_psd
   (
   .clk(clk),
   .a(din_PSD), 
   .b(dds_din_sin),
   .ce(Ce_PSD), 
   .sclr(Sclr_PSD), 
   .p(dout_mul_R)
   );
   
   
   
   multiplier_i_psd INST_multiplier_i_psd
   (
   .clk(clk),
   .a(din_PSD), 
   .b(dds_din_cos),
   .ce(Ce_PSD),
   .sclr(Sclr_PSD),
   .p(dout_mul_I)
   );
   
   
   accumulator_r_psd INST_accumulator_r_psd
   (
   .b(dout_mul_R), 
   .clk(clk), 
   .ce(Ce_PSD), 
   .sclr(Sclr_PSD),
   .q(dout_acc_R)
   );
   
   
   accumulator_i_psd INST_accumulator_i_psd
   (
   .b(dout_mul_I),
   .clk(clk), 
   .ce(Ce_PSD),
   .sclr(Sclr_PSD),
   .q(dout_acc_I)
   );
   
   
   floating_point_r_psd INST_floating_point_r_psd
   (
   .aclk(clk), 
   .s_axis_a_tvalid(R_tvalid),
   .s_axis_a_tdata(din_flo_R),
   .m_axis_result_tvalid(tvalid_R),
   .m_axis_result_tdata(dout_flo_R)
   );
   
   
   floating_point_i_psd INST_floating_point_i_psd
   (
   .aclk(clk),
   .s_axis_a_tvalid(I_tvalid),
   .s_axis_a_tdata(din_flo_I),
   .m_axis_result_tvalid(tvalid_I),
   .m_axis_result_tdata(dout_flo_I)
   );
   assign din_PSD[13] = ~top_ad_din[13];
   assign din_PSD[12:0] = top_ad_din[12:0];
   
   
   always @(top_din)
      case (top_din)
         4'h0 :
            Cnt_PSD <= 640;
         4'hF :
            Cnt_PSD <= 1280;			
         4'h1 :
            Cnt_PSD <= 240;
         4'h2 :
            Cnt_PSD <= 320;
         4'h3 :
            Cnt_PSD <= 213;
         4'h4 :
            Cnt_PSD <= 160;//1K
         4'h5 :
            //Cnt_PSD <= 480;
			Cnt_PSD <= 256;
         4'h6 :
            Cnt_PSD <= 27;
         4'h7 :
            Cnt_PSD <= 23;//10K
         4'h8 :
            Cnt_PSD <= 20;
         4'h9 :
            Cnt_PSD <= 18;
         4'hA :
            Cnt_PSD <= 16;

         default :
            Cnt_PSD <= 0;
      endcase
   
   
   always @(negedge rst or posedge clk)
   begin: xhdl0
      reg [18:0]    n;
      reg           start;
      reg           startt;
      
      begin
         if (rst == 1'b0)
         begin
            n = 0;
            start = 1'b0;
            startt= 1'b0;
            top_ce_d <= 1'b0;
            delay_psd_d<=1'b0;
            Ce_PSD    <=1'b0;
            rdy_mem <= 1'b0;
            din_flo_R <= {48{1'b0}};
            din_flo_I <= {48{1'b0}};
         end
         else
         begin
            top_ce_d <= top_ce;
            delay_psd_d<=delay_psd;
            if (top_ce == 1'b1 & top_ce_d == 1'b0)
               start = 1'b1;
            if (delay_psd_d == 1'b1 & delay_psd == 1'b0)
                startt = 1'b1;
            
            
            if (start)
            begin
                if (startt)
                
                    begin
                    if (n == Idle_Time)
                    begin
                        Ce_PSD <= 1'b1;
                        R_tvalid <= 1'b0;
                        I_tvalid <= 1'b0;
                    end
                    else if (n == Cnt_PSD + Idle_Time+2)
                    begin
                        Ce_PSD <= 1'b0;
                        Sclr_PSD <= 1'b1;
                        R_tvalid <= 1'b1;
                        I_tvalid <= 1'b1;
                        din_flo_R[43:0] <= dout_acc_R;
                        din_flo_I[43:0] <= dout_acc_I;
                    end
                    else if (n == Cnt_PSD + Idle_Time+3)
                        Sclr_PSD <= 1'b0;
                    
                    if (n < Cnt_PSD + Idle_Time+4)
                        n = n + 1;
                    else if (tvalid_R == 1'b1 & tvalid_I == 1'b1)
                    begin
                        rdy_mem <= 1'b1;
                        n = 0;
                        start = 1'b0;
                        startt = 1'b0;
                    end
                    end
                else if (startt == 1'b0)
                    begin
                        if (n == Idle_Time)
                        begin
                            Ce_PSD <= 1'b1;
                            R_tvalid <= 1'b0;
                            I_tvalid <= 1'b0;
                        end
                        else if (n == Cnt_PSD + Idle_Time+2)
                        begin
                            Ce_PSD <= 1'b0;
                            Sclr_PSD <= 1'b1;
                            R_tvalid <= 1'b1;
                            I_tvalid <= 1'b1;
                            din_flo_R[43:0] <= dout_acc_R;
                            din_flo_I[43:0] <= dout_acc_I;
                        end
                        else if (n == Cnt_PSD + Idle_Time+3)
                            Sclr_PSD <= 1'b0;
                        
                        if (n < Cnt_PSD + Idle_Time+4)
                            n = n + 1;
                        else if (tvalid_R == 1'b1 & tvalid_I == 1'b1)
                        begin
                            rdy_mem <= 1'b1;
                            n = 0;
                            start = 1'b0;
                            startt= 1'b0;
                        end
                    end
            end    
            else rdy_mem <= 1'b0;
         end        
         
      end
   end
   
   assign dout_mem = {dout_flo_R, dout_flo_I};
   
endmodule
