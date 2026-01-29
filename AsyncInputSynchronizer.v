// sincronizador de entrada assíncrona
module AsyncInputSynchronizer (
	input wire clk, // clock do sistema
	input wire asyncn, // input assíncrono (reset ou preset)
	output wire syncn // output de reset ou preset síncrono
);

	reg first_ff, second_ff; 
	// é acionado quando o clock está na borda de subida ou um comando assíncrono é acionado na borda de descida
	always@(posedge clk, negedge asyncn) 
		begin
			if(asyncn == 0)
				begin
					first_ff <= 0;
					second_ff <= 0;
				end
			else
				begin
					first_ff <= 1;
					second_ff <= first_ff;
				end	
		end
	
	assign syncn = second_ff;

endmodule 