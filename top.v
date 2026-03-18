module TOP(
        input wire                 CLK,
        input wire                 RST, 
       
        input wire                 flag_a,//非空标志高电平有效
        input wire                 flag_d, //a和d与固件相反，固件中EP2对应B对应这里a，EP6对应C对应这里d
    //    output wire                ifclk,
        output wire                sloe, 
        output wire                slrd, 
        output wire                slwr, 
        output wire                pktend,
        output wire[1:0]           fifo_addr,
        inout wire[15:0]           usb_data,
       
        output wire[13:0]          DB_DA,
        output wire                CLK_DA,
    
        input wire[13:0]           BIT_AD,
        input wire                 OTR_AD, 
        output wire                CLK_AD, 
        
        output wire[5:0]           SER, 
        output wire                SRCLK, 
        output wire                RCLK,
        output wire                SRCLR_N, 
       
        output wire                LED,
        
        output wire [1:0]          A_MUX
 );

   wire ifclk;
   wire             CLOCK;
   wire             CLK_DDS;
   reg [3:0]        UP_INSTR_TOP;
   reg [7:0]        UP_MODE_TOP;
   reg              TOP_ce_DDS;
   reg [3:0]        TOP_data_DDS;
   
   reg              TOP_ce_MEM;
   reg [8:0]       TOP_data_MEM;
   
   reg              TOP_ce_MUX;
   wire [15:0]       TOP_data_m_MUX;
   wire [7:0]       TOP_data_e_MUX;
   
   reg              TOP_ce_PSD;
   reg [3:0]        TOP_data_PSD;
   
   reg              TOP_CE_RUN;
   reg              TOP_CE_RUN_d;
   wire             DDS_rdy_TOP;
   wire [13:0]      DDS_data_sin_PSD;
   wire [13:0]      DDS_data_cos_PSD;
   wire [147:0]      MEM_data_TOP;
   wire  [143:0]     TOP_data_MUX;
   wire [15:0]      MEM_data_USB;
   wire             MEM_full_TOP;
   wire             MEM_full_USB;
   wire             MUX_rdy_TOP;
   wire [63:0]      PSD_data_MEM;
   wire             MUX_delay_PSD;
   wire             PSD_rdy_MEM;
   reg              PSD_rdy_MEM_d;
   wire             USB_ce_MEM;
   wire             USB_ce_TOP;
   reg              USB_ce_TOP_d;
   wire [15:0]      USB_data_TOP;
   parameter [1:0]  state_IDLE = 0,
                    state_EXCIT = 1,
                    state_RUN = 2;
   reg [1:0]        pr_state;
   reg [1:0]        nx_state;
   parameter [1:0]  condition_STAND = 0,
                    condition_ADDR = 1,
                    condition_SWITCH = 2,
                    condition_DEMO = 3;
   reg [1:0]        pr_condition;
   reg [1:0]        nx_condition;
   reg [8:0]        CNT;
   reg [8:0]        CNT_8_electrodes;
   reg [8:0]        CNT_12_electrodes;
   reg [8:0]        CNT_16_electrodes;
   reg [8:0]        CNT_D8_electrodes ;
   reg [8:0]		Number_of_boundary_measurements ; 
   wire [7:0]       CTR;
   wire             PSD_rdy_TOP;
   reg [2:0]        PSD_rdy_delay;
   wire             DEMO_rdy_TOP;
   wire             DEMO_rdy_TOP_d;
   wire             TRANS_rdy_TOP;
   reg              RUN_rdy_TOP;
   reg              frame_head;
   wire             DDSS_rdy_TOP;//开关切换
   wire             wr_clk;

     clk_wiz_top inst_clk_wiz_top
   (// Clock in ports
    .CLK_IN1(CLK),     // IN  48MHz
    // Clock (CLOCK),
    .CLK_OUT1(CLOCK),     // OUT  48MHz
    .CLK_OUT2(wr_clk),      // OUT	48MHz
    .CLK_OUT3(CLK_AD),     // OUT	8MHz
    .CLK_OUT4(CLK_DDS),     // OUT	32MHz
    .CLK_OUT5(CLK_DA),		//	32MHz
    .CLK_OUT6(CLK_PSD)		//	32MHz
    );    // OUT
   
   DDS Inst_DDS
   (
        .clk(CLK_DDS), 
        .rst(RST), 
        .top_ce(TOP_ce_DDS),
        .top_din(TOP_data_DDS),
        .rdy_top(DDS_rdy_TOP),
        .dout_TOP(DDSS_rdy_TOP),
        .dout_da_top(DB_DA), 
        .dout_sin_psd(DDS_data_sin_PSD),
        .dout_cos_psd(DDS_data_cos_PSD)
   );
   
   MEM Inst_MEM
   (
        .clk(CLOCK),
        .wr_clk(wr_clk),
        .rst(RST), 
        .frame_head(frame_head),
        .top_rom_ce(TOP_ce_MEM), 
        .top_rom_din(TOP_data_MEM),
        .top_rom_dout(MEM_data_TOP),
        .psd_fifo_ce(PSD_rdy_MEM),
        .psd_fifo_din(PSD_data_MEM),
        .usb_fifo_ce(USB_ce_MEM), 
        .dout_fifo_usb(MEM_data_USB),
        .full_fifo_top(MEM_full_TOP),
        .full_fifo_usb(MEM_full_USB)
   );
   
   MUX Inst_MUX
   (
        .clk(CLOCK),
        .rst(RST), 
        .top_ce(TOP_ce_MUX),
        .DIN_TOP(TOP_data_MUX),
        .ser_0(SER[0]), 
        .ser_1(SER[1]),
        .ser_2(SER[2]), 
        .ser_3(SER[3]),
		.ser_4(SER[4]),
		.ser_5(SER[5]),
        .srclk(SRCLK),
        .rclk(RCLK),
        .srclr_n(SRCLR_N), 
        .rdy_top(MUX_rdy_TOP),
        .delay_psd(MUX_delay_PSD)
   );
   
   PSD Inst_PSD
   (
        .clk(CLK_PSD), 
        .rst(RST), 
        .delay_psd(MUX_delay_PSD),
        .top_ce(TOP_ce_PSD),
        .top_din(TOP_data_PSD),
        .top_ad_din(BIT_AD), 
        .dds_din_sin(DDS_data_sin_PSD), 
        .dds_din_cos(DDS_data_cos_PSD), 
        .dout_mem(PSD_data_MEM), 
        .rdy_mem(PSD_rdy_MEM)
   );
   
   USB Inst_USB
   (
        .clk(CLOCK),
        .rst(RST),
        .flag_a(flag_a),
        .flag_d(flag_d),
        .ce_mem(USB_ce_MEM),
        .mem_din(MEM_data_USB), 
        .mem_full(MEM_full_USB), 
        .ce_top(USB_ce_TOP), 
        .dout_top(USB_data_TOP), 
        .sloe(sloe),
        .slrd(slrd), 
        .slwr(slwr), 
        .pktend(pktend),
        .fifo_addr(fifo_addr), 
        .usb_data(usb_data)
   );
   assign LED = ~OTR_AD;

assign TOP_data_MUX = MEM_data_TOP[147:4]; 
//assign TOP_data_MUX[31:24] = MEM_data_TOP[35:28]; 
//assign TOP_data_MUX[23:0] = 24'h000000; 
assign A_MUX[1:0] = MEM_data_TOP[1:0];
 //assign TOP_data_MUX = 32'h02400000; //1-7
 //assign TOP_data_MUX = 32'h84000000; 
 //assign A_MUX[1:0] = 2'b11;
 //assign A_MUX[1:0] = 2'b00;
 
   
//指令   
   always @(negedge RST or posedge CLOCK)
      if (RST == 1'b0)
      begin
         USB_ce_TOP_d <= 1'b0;
         UP_INSTR_TOP <= {4{1'b0}};
         TOP_data_DDS <= {4{1'b0}};
         TOP_data_PSD <= {4{1'b0}};
         UP_MODE_TOP  <= {8{1'b1}};
      end
      else 
      begin
         USB_ce_TOP_d <= USB_ce_TOP;
         if (USB_ce_TOP == 1'b1 & USB_ce_TOP_d == 1'b0)
         begin
            UP_INSTR_TOP <= USB_data_TOP[15:12];
            TOP_data_DDS <= USB_data_TOP[11:8];
            TOP_data_PSD <= USB_data_TOP[11:8];
            UP_MODE_TOP  <= USB_data_TOP[7:0];
         end
      end
      
 //主状态机  
   always @(negedge RST or posedge CLOCK)
      if (RST == 1'b0)
         pr_state <= state_IDLE;
      else 
         pr_state <= nx_state;
   
   
   always @(pr_state or UP_INSTR_TOP or DDS_rdy_TOP or TRANS_rdy_TOP)
      case (pr_state)
         
         state_IDLE :
            begin
               TOP_ce_DDS <= 1'b0;
               TOP_CE_RUN <= 1'b0;
               if (UP_INSTR_TOP == 4'h1)
                  nx_state <= state_EXCIT;
               else
                  nx_state <= state_IDLE;
            end
         
         state_EXCIT :
            begin
               TOP_ce_DDS <= 1'b1;
               TOP_CE_RUN <= 1'b0;
               if (UP_INSTR_TOP == 4'h8)
                  nx_state <= state_IDLE;
               else if (DDS_rdy_TOP == 1'b1)
                  nx_state <= state_RUN;
               else
                  nx_state <= state_EXCIT;
            end
         
         state_RUN :
            begin
               TOP_ce_DDS <= 1'b0;
               TOP_CE_RUN <= 1'b1;
               if (UP_INSTR_TOP == 4'h8)
                  nx_state <= state_IDLE;
               else
                  nx_state <= state_RUN;
            end
      endcase
   
   
 //副状态机  
   always @(negedge RST or posedge CLOCK)
      if (RST == 1'b0)
         pr_condition <= condition_STAND;
      else 
         pr_condition <= nx_condition;
   
   
   always @(pr_condition or RUN_rdy_TOP or UP_INSTR_TOP or MUX_rdy_TOP or DEMO_rdy_TOP or PSD_rdy_TOP or DDSS_rdy_TOP)
      case (pr_condition)
         
         condition_STAND :
            begin
               TOP_ce_PSD <= 1'b0;
               TOP_ce_MUX <= 1'b0;
               TOP_ce_MEM <= 1'b0;
               if (RUN_rdy_TOP == 1'b1)
                  nx_condition <= condition_ADDR;
               else
                  nx_condition <= condition_STAND;
            end
         
         condition_ADDR :
            begin
               TOP_ce_PSD <= 1'b0;
               TOP_ce_MUX <= 1'b0;
               TOP_ce_MEM <= 1'b1;
               if (UP_INSTR_TOP == 4'h8)
                  nx_condition <= condition_STAND;
               else if (DDSS_rdy_TOP == 1'b1)
                   nx_condition <= condition_SWITCH;
               else
                  nx_condition <= condition_ADDR;
            end
         
         condition_SWITCH :
            begin
               TOP_ce_PSD <= 1'b0;
               TOP_ce_MUX <= 1'b1;
               TOP_ce_MEM <= 1'b1;
               if (UP_INSTR_TOP == 4'h8)
                  nx_condition <= condition_STAND;
               else if (MUX_rdy_TOP == 1'b1)
                  nx_condition <= condition_DEMO;
               else
                  nx_condition <= condition_SWITCH;
            end
         
         condition_DEMO :
            begin
               TOP_ce_PSD <= 1'b1;
               TOP_ce_MUX <= 1'b0;
               TOP_ce_MEM <= 1'b0;
               if (UP_INSTR_TOP == 4'h8)
                  nx_condition <= condition_STAND;
               else if (PSD_rdy_TOP == 1'b1)
                  nx_condition <= condition_ADDR;
               else
                  nx_condition <= condition_DEMO;
            end
      endcase
   
   
   
  always @(negedge RST or posedge CLOCK)
   begin: xhdl2
      reg [8:0]        n;
      reg              start;
      if (RST == 1'b0)begin
         CNT <= 0;
         CNT_8_electrodes  <=   0;
         CNT_12_electrodes <=  0;
         CNT_16_electrodes <=  94;
         CNT_D8_electrodes <= 214;
         start = 1'b0;
         n = 0;
         frame_head<=0;
      end
      else begin
         PSD_rdy_MEM_d <= PSD_rdy_MEM;
         if (PSD_rdy_MEM == 1'b1 & PSD_rdy_MEM_d == 1'b0)
         begin
            CNT <= CNT + 1;
            CNT_8_electrodes <= CNT_8_electrodes + 1;
            CNT_12_electrodes <= CNT_12_electrodes + 1;
            CNT_16_electrodes <= CNT_16_electrodes + 1;
            CNT_D8_electrodes <= CNT_D8_electrodes + 1;
         end
         
         if (CNT == Number_of_boundary_measurements)begin
            CNT <= 0;       
            frame_head   <= 1;         
         end        
         if (CNT == 0)
            frame_head <=0;
         if (CNT_8_electrodes == 28)
            CNT_8_electrodes <= 0;
         if (CNT_12_electrodes == 360)
            CNT_12_electrodes <= 0;
         if (CNT_16_electrodes == 214)
            CNT_16_electrodes <= 94;
         if (CNT_D8_electrodes == 270)
            CNT_D8_electrodes <= 214;
         
      end
   end
   
   
   always @(posedge CLOCK)
      
         case (UP_MODE_TOP)
            8'h01 :
			begin
               	Number_of_boundary_measurements <= 28;//8电极
				TOP_data_MEM <= CNT_8_electrodes;//8电极
			end
            8'h02 :
			begin
                Number_of_boundary_measurements <= 360;//12电极
				TOP_data_MEM <= CNT_12_electrodes;//12电极
			end
            8'h04 :
			begin
                Number_of_boundary_measurements <= 120;//16电极
				TOP_data_MEM <= CNT_16_electrodes;//16电极
			end
            8'h08 :
			begin
                Number_of_boundary_measurements <= 56;//16电极
				TOP_data_MEM <= CNT_D8_electrodes;//16电极
			end
            default :
               ;
         endcase
    
   always @(posedge CLOCK)
      
      begin
         PSD_rdy_delay[0] <= PSD_rdy_MEM;
         PSD_rdy_delay[1] <= PSD_rdy_delay[0];
         PSD_rdy_delay[2] <= PSD_rdy_delay[1];
      end
   assign PSD_rdy_TOP = PSD_rdy_delay[2];
   
   
   always @(negedge RST or posedge CLOCK)
      if (RST == 1'b0)
      begin
         TOP_CE_RUN_d <= 1'b0;
         RUN_rdy_TOP <= 1'b0;
      end
      else 
      begin
         TOP_CE_RUN_d <= TOP_CE_RUN;
         if (TOP_CE_RUN == 1'b1 & TOP_CE_RUN_d == 1'b0)
            RUN_rdy_TOP <= 1'b1;
         else
            RUN_rdy_TOP <= 1'b0;
      end
   
endmodule
