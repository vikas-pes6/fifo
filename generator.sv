class generator;
    rand transaction trans;
    mailbox    gen2drv;
    int   repeat_count;
    event  drv2gen;

    function new(mailbox gen2drv, event drv2gen);
        this.gen2drv= gen2drv;
        this.drv2gen = drv2gen;
    endfunction

    task main();
        repeat (repeat_count) begin
            trans = new();
            if (!trans.randomize())
                $fatal(1, "Gen::trans randomization failed");
            gen2drv.put(trans.copy());
        end
        -> drv2gen;
    endtask
endclass
