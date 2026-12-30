class driver;
    int                   no_trans;
    virtual fifo_intf     vif_fifo;
    mailbox               gen2drv;

    function new(virtual fifo_intf vif_fifo, mailbox gen2drv);
        this.vif_fifo = vif_fifo;
        this.gen2drv  = gen2drv;
    endfunction

    task reset();
        $display("[%0t] Driver: resetting", $time);
        vif_fifo.driver_cb.data_in <= 32'h0;
        vif_fifo.driver_cb.wr_en   <= 1'b0;
        vif_fifo.driver_cb.rd_en   <= 1'b0;
        wait (vif_fifo.rst == 1'b1);
        @(posedge vif_fifo.clk);
        wait (vif_fifo.rst == 1'b0);
        $display("[%0t] Driver: done resetting", $time);
    endtask

    task drive();
        transaction trans;
        forever begin
            gen2drv.get(trans);

            @(posedge vif_fifo.clk);
            if (trans.wr_en) begin
                vif_fifo.driver_cb.wr_en   <= 1'b1;
                vif_fifo.driver_cb.rd_en   <= 1'b0;
                vif_fifo.driver_cb.data_in <= trans.data_in;
                @(posedge vif_fifo.clk);
                vif_fifo.driver_cb.wr_en   <= 1'b0;
                $display("[%0t] DRV WR: data_in=%0h full=%b empty=%b",
                         $time, trans.data_in,
                         vif_fifo.driver_cb.full, vif_fifo.driver_cb.empty);
            end else if (trans.rd_en) begin
                vif_fifo.driver_cb.rd_en   <= 1'b1;
                vif_fifo.driver_cb.wr_en   <= 1'b0;
                @(posedge vif_fifo.clk);
                vif_fifo.driver_cb.rd_en   <= 1'b0;
                @(posedge vif_fifo.clk);
                trans.data_op = vif_fifo.driver_cb.data_op;
                $display("[%0t] DRV RD: data_op=%0h full=%b empty=%b",
                         $time, trans.data_op,
                         vif_fifo.driver_cb.full, vif_fifo.driver_cb.empty);
            end
            no_trans++;
        end
    endtask

    task main();
        fork
            drive();
            begin
                @(posedge vif_fifo.rst);
                vif_fifo.driver_cb.wr_en   <= 1'b0;
                vif_fifo.driver_cb.rd_en   <= 1'b0;
                vif_fifo.driver_cb.data_in <= 32'h0;
            end
        join_none
    endtask
endclass
