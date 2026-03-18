module MEM(

            input wire            clk, 
            input wire            wr_clk,
            input wire            rst, 
            
            input wire            frame_head,
            input wire            top_rom_ce, 
            input wire[8:0]       top_rom_din, 
            output wire[147:0]     top_rom_dout, 
        
            input  wire           psd_fifo_ce, 
            input wire[63:0]      psd_fifo_din, 
        
            input  wire           usb_fifo_ce, 
            output wire[15:0]     dout_fifo_usb, 
        
            output  wire          full_fifo_top, 
            output  wire          full_fifo_usb
            
);      

   
   
   reg    psd_fifo_ce_d;
   
   reg    wr_en;
   reg    rd_en;
   wire   empty;
   reg    usb_fifo_ce_d;
   reg    frame_head_d;
   wire [63:0]psd_fifo_din_d;
   
   INST_rom_mem IINST_rom_mem(
   
   .clka(clk), 
   .ena(top_rom_ce), 
   .addra(top_rom_din), 
   .douta(top_rom_dout)
   
   );

   
   fifo_mem INST_fifo_mem(
   
    .wr_clk(clk), 
    .rd_clk(clk), 
    .din(psd_fifo_din_d), 
    .wr_en(wr_en), 
    .rd_en(rd_en), 
    .dout(dout_fifo_usb), 
    .full(full_fifo_top), 
    .empty(empty), 
    .prog_full(full_fifo_usb)
   
   );

    always @(posedge clk or negedge rst)
    
      if (rst == 1'b0)
      begin
         frame_head_d <= 0;
      end
      else 
        begin 
            frame_head_d <= frame_head;
        end




assign psd_fifo_din_d =(frame_head_d == 1'b1) ? {64'hAAAA111111115555} : psd_fifo_din;//激励通道切换时的分隔符//111111未来为校验码

   always @(posedge clk or negedge rst) 
   begin: xhdl0
      reg [7:0]n;
      reg start;
      
      begin
         if (rst == 1'b0)
         begin
            n = 0;
            start = 1'b0;
            rd_en <= 1'b0;
            usb_fifo_ce_d <= 1'b0;
         end
         else
         begin
            usb_fifo_ce_d <= usb_fifo_ce;
            if (usb_fifo_ce == 1'b1 & usb_fifo_ce_d == 1'b0)
            begin
               n = 0;
               start = 1'b1;
               rd_en <= 1'b1;
            end
            
            if (start)
            begin
               
               if (n < 228)
                  n = n + 1;
               else
               begin
                  n = 0;
                  rd_en <= 1'b0;
                  start = 1'b0;
               end
            end
         end
      end
   end
   
   
   always @(negedge rst or posedge clk)
      if (rst == 1'b0)
      begin
         psd_fifo_ce_d <= 1'b0;
         wr_en <= 1'b0;
      end
      else 
      begin
         psd_fifo_ce_d <= psd_fifo_ce;
         if ((psd_fifo_ce == 1'b1 & psd_fifo_ce_d == 1'b0)|(frame_head))
            wr_en <= 1'b1;
         else
            wr_en <= 1'b0;
      end
   
endmodule
