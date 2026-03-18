
module DDS(
        
            input wire                      clk, 
            input wire                      rst, 
        
            input wire                      top_ce, 
            input wire[3:0]                 top_din, 
            
            output wire                     rdy_top, 
            
            output wire[13:0]               dout_da_top, 
            
            output wire[13:0]               dout_sin_psd, 
            output wire[13:0]               dout_cos_psd,
            output wire                     dout_TOP
);

   reg           CE_DDS;
   reg           WE_DDS;
   reg           top_ce_D;
   wire          LOCKED;
   
   reg [47:0]    Data;
   wire          Rdy;
   wire [13:0]   sine;
   wire [13:0]   sinee;
   wire [13:0]   cosine;
   wire          sine_sum;
   wire          cosine_sum;
   wire          rst1;
   wire			 dout_TOP_logo;
   
   assign rst1 = (~rst);
   
   dds_compiler_dds INST_dds_compiler_dds
   (
        .ce(CE_DDS), 
        .clk(clk), 
        .sclr(rst1), 
        .we(WE_DDS), 
        .data(Data), 
        .rdy(Rdy), 
        .cosine(cosine),
        .sine(sine)
   );

   	assign sine_sum   = ( sine[10] && sine[11] && sine[12] && sine[13]);
	assign cosine_sum = ( cosine[6] && cosine[7] && cosine[8] && cosine[9] && cosine[10] && cosine[11] && cosine[12]);
	assign dout_TOP_logo   = (sine_sum && cosine_sum) ;
assign dout_TOP = 1'b1;	
   
   
   always @(posedge clk or negedge rst)
      
      begin
         if (rst == 1'b0)
            WE_DDS <= 1'b1;
         else if (Rdy == 1'b1)
            WE_DDS <= 1'b0;
      end
   
   always @(posedge clk or negedge rst)
      
      begin
         if (rst == 1'b0)
            top_ce_D <= 1'b0;
         else
            top_ce_D <= top_ce;
      end
   
   always @(posedge clk or negedge rst)
      
      begin
         if (rst == 1'b0)
            CE_DDS <= 1'b0;
         else if (top_ce == 1'b1 & top_ce_D == 1'b0)
            CE_DDS <= 1'b1;
      end
   
   always @(top_din)
      case (top_din)
         4'h0 :
            Data <= 32'h00000000;
         4'hF :
            Data <= 32'h00666666;			
         4'h1 :
            Data <= 48'h00cccccccccc;//100k  h00cccccc; h00cccccccccc;
         4'h2 :
            Data <= 32'h0199999a;
         4'h3 :
            Data <= 32'h02666666;//300k
         4'h4 :
            Data <= 32'h03333333;//400k
         4'h5 :
            Data <= 32'h04000000;//500k
         4'h6 :
            Data <= 32'h04cccccd;
         4'h7 :
            Data <= 32'h0599999a;//32'h00147ae1;
         4'h8 :
            Data <= 32'h06666666;
         4'h9 :
            Data <= 32'h07333333;
         4'hA :
            Data <= 32'h08000000;

         default :
            Data <= 32'h00000000;
      endcase
   
   assign dout_da_top[13] = (~sine[13]);
   assign dout_da_top[12:0] = sine[12:0];
   assign dout_sin_psd = sine;
   assign dout_cos_psd = cosine;
   assign rdy_top = Rdy;
   
endmodule
