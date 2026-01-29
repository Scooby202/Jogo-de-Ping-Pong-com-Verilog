// Módulo que gera os gráficos do jogo Pong na tela VGA
// Desenha a bola, raquetes e limites do campo

module pong_graph
	(
		input wire clk, reset, gra_still,
		output reg hit, hit2, miss,
		input wire video_on,
		input wire mode,
		input wire [1:0] btn,
		input wire [1:0] sw,
		input wire [9:0] pix_x, pix_y,
		output reg [11:0] graph_rgb, 
        output wire graph_on
	);
	
	// x, y min(O,O) max(639,479)
	
	localparam MAX_X = 640;
	localparam MAX_Y = 480;
	wire refr_tick;
	
	// parede
	
	localparam WALL_X_L = 0;
	localparam WALL_X_R = 0; 
	
	localparam WALL_X_L2 = 640;
	localparam WALL_X_R2 = 480; 
	
	// barra 
	
	// limite esquerdo e direito
	localparam BAR_X_L = 600;
	localparam BAR_X_R = 603;
	
	localparam BAR_X_L2 = 32;
	localparam BAR_X_R2 = 35;
	
	// controle y + tamanho da barra
	wire [9:0] bar_y_t , bar_y_b;
	localparam BAR_Y_SIZE = 72;
	
	wire [9:0] bar_y_t2 , bar_y_b2;
	localparam BAR_Y_SIZE2 = 72;
	
	// registrador da posição da barra 
	reg [9:0] bar_y_reg, bar_y_next;
	
	reg [9:0] bar_y_reg2, bar_y_next2;
	
	// velocidade da barra
	localparam BAR_V = 4; 
	
	// hitbox da bola (quadrado)
	
	localparam BALL_SIZE = 8;
	
	// limites direito e esquerdo 
	wire [9:0] ball_x_l , ball_x_r ;
	
	// limites cima e baixo 
	wire [9:0] ball_y_t , ball_y_b;
	
	// registradores para movimento
	reg [9:0] ball_x_reg , ball_y_reg ;
	
	wire [9:0] ball_x_next , ball_y_next ;
	
	// registradores para velocidade da bola
	reg [9:0] x_delta_reg , x_delta_next ;
	reg [9:0] y_delta_reg, y_delta_next;
	
	// velocidade positiva e negativa
	localparam BALL_V_P = 2;
	localparam BALL_V_N = -2; 

    // bola redonda

    wire [2:0] rom_addr, rom_col;
    reg [7:0] rom_data;
    wire rom_bit; 

    // sinais de saída dos objetos
    wire wall_on, wall_on2, bar_on, bar_on2, sq_ball_on, rd_ball_on;
    wire [11:0] wall_rgb, bar_rgb, ball_rgb;

    // ROM com a imagem de uma bola redonda

    always @*
    case (rom_addr)
        3'h0: rom_data = 8'b00111100; //   ****
        3'h1: rom_data = 8'b01111110; //  ******
        3'h2: rom_data = 8'b11111111; // ********
        3'h3: rom_data = 8'b11111111; // ********
        3'h4: rom_data = 8'b11111111; // ********
        3'h5: rom_data = 8'b11111111; // ********
        3'h6: rom_data = 8'b01111110; //  ******
        3'h7: rom_data = 8'b00111100; //   ****
    endcase 

    // atualização dos registradores
    always @(posedge clk, posedge reset)
        if (reset)
            begin
                bar_y_reg <= 0;
				bar_y_reg2 <= 0;
                ball_x_reg <= 0;
                ball_y_reg <= 0;
                x_delta_reg <= 10'h004;
                y_delta_reg <= 10'h004;
            end
        else
            begin
                bar_y_reg <= bar_y_next ;
				bar_y_reg2 <= bar_y_next2 ;
                ball_x_reg <= ball_x_next ;
                ball_y_reg <= ball_y_next ;
                x_delta_reg <= x_delta_next ;
                y_delta_reg <= y_delta_next ;
            end

    assign refr_tick = (pix_y == 481) && (pix_x == 0); 

    // verificação se o pixel está na parede
    assign wall_on = (WALL_X_L <= pix_x) && (pix_x <= WALL_X_R);
	assign wall_on2 = (WALL_X_L2 <= pix_x) && (pix_x <= WALL_X_R2);
	 
    // saida do rgb da parede
    assign wall_rgb = 12'h0ff; // blue 
    
    // limites
    assign bar_y_t = bar_y_reg;
    assign bar_y_b = bar_y_t + BAR_Y_SIZE - 1;
	 
	assign bar_y_t2 = bar_y_reg2;
    assign bar_y_b2 = bar_y_t2 + BAR_Y_SIZE - 1;
    
    // pixel within bar
    assign bar_on = (BAR_X_L <= pix_x) && (pix_x <= BAR_X_R) && (bar_y_t <= pix_y) && (pix_y <= bar_y_b);
	assign bar_on2 = (BAR_X_L2 <= pix_x) && (pix_x <= BAR_X_R2) && (bar_y_t2 <= pix_y) && (pix_y <= bar_y_b2);
    
    // saida do rgb da barra
    assign bar_rgb = 12'h0f0; // green 

    // mudança da posição da barra

    always @*
    begin
        bar_y_next = bar_y_reg; // não move
		bar_y_next2 = bar_y_reg2;
        if (refr_tick)
            if (btn[1] & (bar_y_b < (MAX_Y - 1 - BAR_V)))//asdasd
                bar_y_next = bar_y_reg + BAR_V; // move para baixo
            
            else if (btn[0] & (bar_y_t > BAR_V)) //asdasda
                bar_y_next = bar_y_reg - BAR_V; // move para cima
			if (refr_tick)
            if ((sw == 1) & (bar_y_b2 < (MAX_Y - 1 - BAR_V)))//asdasd
                bar_y_next2 = bar_y_reg2 + BAR_V; // move para baixo
            
            else if ((sw == 0) & (bar_y_t2 > BAR_V)) //asdasda
                bar_y_next2 = bar_y_reg2 - BAR_V; // move para cima	 
	end 

    // bola

    // limites 
    assign ball_x_l = ball_x_reg;
    assign ball_y_t = ball_y_reg;
    assign ball_x_r = ball_x_l + BALL_SIZE - 1;
    assign ball_y_b = ball_y_t + BALL_SIZE - 1; 

    // pixel está dentro da bola 
    assign sq_ball_on = (ball_x_l <= pix_x) && (pix_x <= ball_x_r) && (ball_y_t <= pix_y) && (pix_y <= ball_y_b); 

    // mapeamento da localização do pixel atual da ROM 
    assign rom_addr = pix_y[2:0] - ball_y_t[2:0];
    assign rom_col = pix_x[2:0] - ball_x_l[2:0];
    assign rom_bit = rom_data[rom_col]; 

    // pixel está dentro da bola 
    assign rd_ball_on = sq_ball_on & rom_bit; 

    // saida do rgb da bola
    assign ball_rgb = 12'hf00; // red

    // nova posição da bola 
    assign ball_x_next = (gra_still) ? MAX_X/2 : (refr_tick) ? ball_x_reg + x_delta_reg : ball_x_reg;
    assign ball_y_next = (gra_still) ? MAX_Y/2 : (refr_tick) ? ball_y_reg + y_delta_reg : ball_y_reg;

    // nova velocidade da bola 

    always @*
    begin 
        hit = 1'b0;
		hit2 = 1'b0;
        miss = 1'b0; 
        x_delta_next = x_delta_reg;
        y_delta_next = y_delta_reg;
        if (gra_still)
            begin
                x_delta_next = BALL_V_N;
                y_delta_next = BALL_V_P;
            end 
        
        else if (ball_y_t < 1) // alcança o topo
            y_delta_next = BALL_V_P;
        
        else if (ball_y_b > (MAX_Y - 1)) // alcança o chão
            y_delta_next = BALL_V_N;
        
        else if (ball_x_l <= WALL_X_R) // bate na parede
				if (mode)
					x_delta_next = BALL_V_N; // bola quica de volta
				else
					x_delta_next = BALL_V_P; //bola nao quica de volta
        
        else if ((BAR_X_L <= ball_x_r ) && (ball_x_r <= BAR_X_R) && (bar_y_t <= ball_y_b) && (ball_y_t <= bar_y_b)) // Verificar se a bola bateu na barra, e marcar os hits
            begin
                x_delta_next = BALL_V_N;
                hit = 1'b1;
            end

        else if ((BAR_X_L2 <= ball_x_r ) && (ball_x_r <= BAR_X_R2) && (bar_y_t2 <= ball_y_b) && (ball_y_t <= bar_y_b2)) // Verificar se a bola bateu na barra, e marcar os hits
            begin
                if (mode)
                begin
                    x_delta_next = BALL_V_P; //bola nao quica de volta
                    hit2 = 1'b1;
                end
                else
                    x_delta_next = BALL_V_N; // bola quica de volta
            end
        
        else if (ball_x_r > MAX_X)
            miss = 1'b1;
		else if (ball_x_r < 0)
            miss = 1'b1;
    end

	 
    always @*
    if (~video_on)
        graph_rgb = 12'h000; // em branco
    else
        if (wall_on)
            graph_rgb = wall_rgb ;
		else if(wall_on2)
			graph_rgb = wall_rgb;
        else if (bar_on)
            graph_rgb = bar_rgb ;
		else if (bar_on2)
			graph_rgb = bar_rgb ;
        else if (rd_ball_on)
            graph_rgb = ball_rgb ;
        else
            graph_rgb = 12'h0ff; // background azul
				
	 assign graph_on = wall_on | wall_on2 | bar_on | bar_on2 | rd_ball_on;

endmodule