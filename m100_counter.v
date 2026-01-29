// Contador que conta até 99 e reinicia

module m100_counter
    (
        input wire clk, reset,
        input wire d_inc, d_clr,
        output wire [3:0] dig0, dig1
    );

    // declaração de sinal
    reg [3: 0] dig0_reg, dig1_reg, dig0_next, dig1_next;

    // registradores
    always @ (posedge clk, posedge reset)
        if (reset) // o valor do contador volta para 0
            begin
                dig1_reg <= 0;
                dig0_reg <= 0;
            end
        else // o contador continua a contar
            begin 
                dig1_reg <= dig1_next;
                dig0_reg <= dig0_next;
            end

    // lógica para o próximo estado
    always @*
		begin
            dig0_next = dig0_reg;
            dig1_next = dig1_reg;
            if (d_clr)
                begin
                    dig0_next = 0;
                    dig1_next = 0;
                end
            else if (d_inc)
                if (dig0_reg==9)
                    begin
                        dig0_next = 0;
                        if (dig1_reg==9)
                            dig1_next = 0;
                        else
                            dig1_next = dig1_reg + 1;
                    end
                else // dig0 não é 9
                    dig0_next = dig0_reg + 1;
		 end

    // saída/output
    assign dig0 = dig0_reg;
    assign dig1 = dig1_reg; 

endmodule