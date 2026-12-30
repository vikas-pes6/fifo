`include "transactions.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"

class environment;
    generator       gen;
    driver          drv;
    monitor         mon;
    scoreboard      scb;

    mailbox         gen2drv;
    mailbox         mon2scb;
    event           drv2gen;
    virtual fifo_intf vif_fifo;

    function new(virtual fifo_intf vif_fifo);
        this.vif_fifo = vif_fifo;
        gen2drv = new();
        mon2scb = new();
        gen     = new(gen2drv, drv2gen);
        drv     = new(vif_fifo, gen2drv);
        mon     = new(vif_fifo, mon2scb);
        scb     = new(mon2scb);
    endfunction

    task pre_test();
        drv.reset();
    endtask

    task test();
        fork
            gen.main();
            drv.main();
            mon.main();
            scb.main();
        join_none
    endtask

    task post_test();
        wait (drv2gen.triggered);
        wait (gen.repeat_count == drv.no_trans);
        repeat (5) @(posedge vif_fifo.clk);
    endtask

    task run();
        pre_test();
        test();
        post_test();
        $finish;
    endtask
endclass
