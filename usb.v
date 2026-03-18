module USB(
        input  wire          clk       , 
        input  wire          rst       , 
                 
        input  wire          flag_a    , 
        input  wire          flag_d    , 
                 
        output reg           ce_mem    , 
        input  wire[15:0]    mem_din   , 
        input  wire          mem_full  , 
                
        output reg           ce_top    , 
        output reg[15:0]     dout_top  , 
                
        output reg           sloe      , 
        output reg           slrd      , 
        output reg           slwr      , 
        output reg           pktend    , 
        output reg[1:0]      fifo_addr , 
        inout  wire[15:0]     usb_data
);
   
   
   parameter [2:0]  state_IDLE = 0,
                    state_READ_1 = 1,
                    state_READ_2 = 2,
                    state_WRITE_1 = 3,
                    state_WRITE_2 = 4,
                    state_WRITE_3 = 5;
                    
   reg [2:0]        pr_state;
   reg [2:0]        nx_state;
   
   reg [1:0]        flag_state;
   reg              cnt;
   reg              cnt_d;
   reg              pktend_e;
   reg [15:0]       usb_data_d;
   
assign usb_data = {usb_data_d[7:0],usb_data_d[15:8]};

   always @(flag_state or mem_din or usb_data)
      if (flag_state == 2'b10)
      begin
         usb_data_d <= mem_din;
         dout_top <= 16'hzzzz;
      end
      else if (flag_state == 2'b01)
      begin
         dout_top <= usb_data;
         usb_data_d <= 16'hzzzz;
      end
      else
      begin
         usb_data_d <= 16'hzzzz;
         dout_top <= 16'hzzzz;
      end
   
   
   always @(negedge rst or posedge clk)
      
      begin
         if (rst == 1'b0)
            pr_state <= state_IDLE;
         else
            pr_state <= nx_state;
      end
   
   
   always @(pr_state or flag_a or flag_d or mem_full or pktend_e)
      case (pr_state)
         
         state_IDLE :
            begin
               fifo_addr <= 2'b10;
               sloe <= 1'b1;
               slrd <= 1'b1;
               slwr <= 1'b1;
               ce_mem <= 1'b0;
               cnt <= 1'b0;
               ce_top <= 1'b0;
               flag_state <= 2'b00;
               if (flag_a == 1'b1)
                  nx_state <= state_READ_1;
               else if (flag_d == 1'b1 & mem_full == 1'b1)
                  nx_state <= state_WRITE_1;
               else
                  nx_state <= state_IDLE;
            end
         
         state_READ_1 :
            begin
               fifo_addr <= 2'b00;
               sloe <= 1'b0;
               slrd <= 1'b1;
               slwr <= 1'b1;
               ce_mem <= 1'b0;
               cnt <= 1'b0;
               ce_top <= 1'b0;
               flag_state <= 2'b01;
               if (flag_a == 1'b0)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_READ_2;
            end
         state_READ_2 :
            begin
               fifo_addr <= 2'b00;
               sloe <= 1'b0;
               slrd <= 1'b0;
               slwr <= 1'b1;
               ce_mem <= 1'b0;
               cnt <= 1'b0;
               ce_top <= 1'b1;
               flag_state <= 2'b01;
               if (flag_a == 1'b0)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_READ_2;
            end
         
         state_WRITE_1 ://前两个状态机意义在哪两个一样
            begin
               fifo_addr <= 2'b10;
               sloe <= 1'b1;
               slrd <= 1'b1;
               slwr <= 1'b1;
               ce_mem <= 1'b1;
               cnt <= 1'b1;
               ce_top <= 1'b0;
               flag_state <= 2'b00;
               if (flag_d == 1'b0 | pktend_e == 1'b0)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_WRITE_2;
            end                  
         state_WRITE_2 :
            begin
               fifo_addr <= 2'b10;
               sloe <= 1'b1;
               slrd <= 1'b1;
               slwr <= 1'b1;
               ce_mem <= 1'b1;
               cnt <= 1'b1;
               ce_top <= 1'b0;
               flag_state <= 2'b00;
               if (flag_d == 1'b0 | pktend_e == 1'b0)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_WRITE_3;
            end

         state_WRITE_3 :
            begin
               fifo_addr <= 2'b10;
               sloe <= 1'b1;
               slrd <= 1'b1;
               slwr <= 1'b0;
               ce_mem <= 1'b1;
               cnt <= 1'b1;
               ce_top <= 1'b0;
               flag_state <= 2'b10;
               if (flag_d == 1'b0 | pktend_e == 1'b0)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_WRITE_3;
            end
      endcase
   
   
   always @(negedge rst or posedge clk)
   begin: xhdl0
      reg [7:0]        n;
      reg              start;
      
      begin
         if (rst == 1'b0)
         begin
            n = 0;
            start = 1'b0;
            pktend <= 1'b1;
            pktend_e <= 1'b1;
            cnt_d <= 1'b0;
         end
         else
         begin
            cnt_d <= cnt;
            if (cnt == 1'b1 & cnt_d == 1'b0)
            begin
               n = 0;
               start = 1'b1;
               pktend <= 1'b1;
               pktend_e <= 1'b1;
            end
            
            if (start)
            begin
               if (n == 228)//为什么读写都是228，没有头帧尾帧BCC吗，pktend一直高？
                  pktend_e <= 1'b0;
               if (n == 229)
                  pktend <= 1'b1;
               
               if (n < 230)
                  n = n + 1;
               else
               begin
                  n = 0;
                  pktend <= 1'b1;
                  pktend_e <= 1'b1;
                  start = 1'b0;
               end
            end
         end
      end
   end
   
endmodule
