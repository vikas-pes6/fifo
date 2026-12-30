class monitor;

    virtual fifo_intf vif_fifo;
    mailbox mon2scb;

    function new(virtual fifo_intf vif_fifo, mailbox mon2scb);
        this.vif_fifo = vif_fifo;
        this.mon2scb  = mon2scb;
    endfunction

    task main();
        transaction trans;
        forever begin
            @(vif_fifo.monitor_cb);
            if (vif_fifo.rst)
                continue;
            if (vif_fifo.monitor_cb.wr_en ||vif_fifo.monitor_cb.rd_en)
                begin
                trans = new();
                trans.wr_en   = vif_fifo.monitor_cb.wr_en;
                trans.rd_en   = vif_fifo.monitor_cb.rd_en;
                trans.data_in = vif_fifo.monitor_cb.data_in;
                trans.full    = vif_fifo.monitor_cb.full;
                trans.empty   = vif_fifo.monitor_cb.empty;
                if (trans.rd_en && !trans.empty) begin
                    @(vif_fifo.monitor_cb);
                    trans.data_op = vif_fifo.monitor_cb.data_op;
                end
                mon2scb.put(trans);
            end
        end
    endtask
endclass
