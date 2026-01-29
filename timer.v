// Módulo de temporizador
// Gera um pulso (tick) a cada N ciclos de clock

module timer
    (
        input wire clk, reset,
        input wire timer_start, timer_tick,
        output wire timer_up
    );

    // declração de sinal
    reg [6:0] timer_reg, timer_next;
    
    // registradores
    always @(posedge clk, posedge reset)
        if (reset)
            timer_reg <= 7'b1111111;
        else 
            timer_reg <= timer_next;
    // lógica do próximo estado
    always @*
        if (timer_start)
            timer_next = 7'b1111111;
        else if ((timer_tick) && (timer_reg != 0))
            timer_next = timer_reg - 1;
        else
            timer_next = timer_reg;
    // saída/output
    assign timer_up = (timer_reg==0);

endmodule 
