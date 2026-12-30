module fifo (
    input  wire        clk,
    input  wire        rst,
    input  wire        wr_en,
    input  wire        rd_en,
    input  wire [31:0] data_in,
    output reg  [31:0] data_op,
    output wire        full,
    output wire        empty
);
    localparam DEPTH = 32;
    localparam ADDR_W = 5; // 2^5 = 32

    reg [31:0] ram [0:DEPTH-1];
    reg [ADDR_W:0] wr_ptr; // [4:0] address, [5] wrap bit
    reg [ADDR_W:0] rd_ptr;

    wire [ADDR_W:0] wr_ptr_next = wr_ptr + 1'b1;
    wire [ADDR_W:0] rd_ptr_next = rd_ptr + 1'b1;

    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W]) &&
                   (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);

    wire do_wr = wr_en && !full && !rd_en;
    wire do_rd = rd_en && !empty && !wr_en;

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr  <= {(ADDR_W+1){1'b0}};
            rd_ptr  <= {(ADDR_W+1){1'b0}};
            data_op <= 32'b0;
        end else begin
            if (do_wr) begin
                ram[wr_ptr[ADDR_W-1:0]] <= data_in;
                wr_ptr <= wr_ptr_next;
            end
            if (do_rd) begin
                data_op <= ram[rd_ptr[ADDR_W-1:0]];
                rd_ptr <= rd_ptr_next;
            end
        end
    end
endmodule
