module tb_top;
    bit clk;
    bit rst;

    always #5 clk = ~clk;

    initial begin
        rst = 1'b1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
    end

    fifo_intf intf (.clk(clk), .rst(rst));
    test      t1   (intf);

    fifo DUT (
        .clk     (intf.clk),
        .rst     (intf.rst),
        .wr_en   (intf.wr_en),
        .rd_en   (intf.rd_en),
        .data_in (intf.data_in),
        .data_op (intf.data_op),
        .full    (intf.full),
        .empty   (intf.empty)
    );
endmodule
