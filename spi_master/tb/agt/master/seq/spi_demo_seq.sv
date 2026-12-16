// Directed transfers first (corner lengths x all lsb/tx_neg/rx_neg combinations),
// then num_xfer random transfers.
class spi_demo_seq extends uvm_sequence #(spi_tlm);

  `uvm_object_utils(spi_demo_seq)

  int unsigned num_xfer = 20;

  function new(string name = "spi_demo_seq");
    super.new(name);
  endfunction

  // len = 0 keeps the random length. sel < 0 keeps the random flags, else sel = {rx_neg,tx_neg,lsb}
  task send(int unsigned len, int sel);
    spi_tlm req = spi_tlm::type_id::create("req");
    start_item(req);
    assert(req.randomize());
    if (len != 0) req.char_len = len;
    if (sel >= 0) begin
      req.lsb    = sel[0];
      req.tx_neg = sel[1];
      req.rx_neg = sel[2];
    end
    finish_item(req);
  endtask

  int unsigned cp_n, cp_err;

  // [CHECKPOINT] line for the phase that just ended: PASS when no UVM_ERROR was reported during it.
  // The scoreboard can report an error a few clocks after the stimulus, so it may land in the next phase.
  function void cp_log(string what);
    uvm_report_server rs = uvm_report_server::get_server();
    int unsigned      e  = rs.get_severity_count(UVM_ERROR);
    cp_n++;
    `uvm_info("CHECKPOINT", $sformatf("%0d. %s ... %s", cp_n, what, e == cp_err ? "PASS" : "FAIL"), UVM_NONE)
    cp_err = e;
  endfunction

  task body;
    int unsigned lens[8] = '{8, 1, 32, 33, 64, 128, 7, 127};
    foreach (lens[i]) send(lens[i], i);
    cp_log("O1 to O5, I1 to I4: directed lengths 8 1 32 33 64 128 7 127, all LSB, Tx_NEG, Rx_NEG");
    repeat (num_xfer) send(0, -1);
    cp_log("random transfers, DIVIDER 1 to 7");
  endtask

endclass
