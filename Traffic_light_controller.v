`timescale 1ns / 1ps


module traffic_light(
        clk,rst,on,currstate,nextstate,out
    );
    input clk,rst,on;
    input [2:0]currstate,nextstate;
    output [1:0]colour1,coulor2,colour3;
    reg [4:0]count;
    reg [2:0]countstate,nextcountstate;

    
    localparam off = 3'b000;
    localparam ns_green = 3'b001;      // rest of the lights are assumed to be red
    localparam ns_yellow = 3'b010;
    localparam we_green = 3'b011;
    localparam we_yellow = 3'b100;
    localparam ew_green = 3'b101;
    localparam ew_yellow = 3'b110;
    localparam all_red = 3'b111;

    localparam RED = 00;
    localparam GREEN = 01;
    localparam YELLOW = 10;
    localparam OFF = 11;

    localparam red_count    = 3'b000;
    localparam green_count  = 3'b001;
    localparam yellow_count = 3'b010;
    localparam count_down   = 3'b011;
    localparam no_count     = 3'b100; // State when counting is disabled or paused
    localparam idle_state   = 3'b101; // State when the system is idle, if needed
    localparam reset_state  = 3'b110; // Reset state, if applicable
    localparam error_state  = 3'b111; // Error or fallback state, if needed


    localparam Red_time=5'b11110;
    localparam Green_time=5'b11010;
    localparam Yellow_time = 5'b00100;

    //next state logic
    always @* begin
        nextstate=currstate; //assigning currstate from last nextstate
        countstate = nextcountstate;

        case(currstate)
            off:
                begin
                    if (on) 
                        nextstate = ns_green;
                        nextcountstate = green_count;
                    else nextstate = off;
                end
            ns_green:
                begin
                    if (on) 
                    begin
                        if (count==5'b00000)
                            nextstate = ns_yellow;
                            nextcountstate = yellow_count; 
                        else 
                            nextstate = ns_green;
                            nextcountstate = count_down;
                    end
                    else 
                        nextstate = off;
                        nextcountstate = no_count;
                end
            ns_yellow:
                begin
                    if (on)
                    begin
                        if (count==5'b00000)
                            nextstate = we_green;
                            nextcountstate = green_count;
                        else
                            nextstate = ns_yellow;
                            nextcountstate = count_down;
                    end
                    else 
                        nextstate = off;
                        nextcountstate = no_count;
                end
            we_green:
                begin
                    if (on)
                    begin
                        if (count==5'b00000)
                            nextstate = we_yellow;
                            nextcountstate = yellow_count; 
                        else 
                            nextstate = we_green;
                            nextcountstate = count_down;
                    end 
                    else
                        nextstate = off;
                        nextcountstate = no_count;
                end
            we_yellow:
                begin
                    if (on)
                    begin
                        if (count==5'b00000)
                            nextstate = ew_green;
                            nextcountstate = green_count; 
                        else 
                            nextstate = we_yellow;
                            nextcountstate = count_down;
                    end 
                    else
                        nextstate = off;
                        nextcountstate = no_count;
                end
            ew_green:
                begin
                    if (on)
                    begin
                        if (count==5'b00000)
                            nextstate = ew_yellow;
                            nextcountstate = yellow_count; 
                        else 
                            nextstate = ew_green;
                            nextcountstate = count_down;
                    end 
                    else
                        nextstate = off;
                        nextcountstate = no_count;
                end
            ew_yellow:
                begin
                    if (on)
                    begin
                        if (count==5'b00000)
                            nextstate = ns_green;
                            nextcountstate = green_count; 
                        else 
                            nextstate = ew_yellow;
                            nextcountstate = count_down;
                    end 
                    else
                        nextstate = off;
                        nextcountstate = no_count;
                end
            all_red: begin
            if (on) begin
                nextstate = ns_green; // Transition back to North-South Green light
                nextcountstate = green_count;
            end else begin
                nextstate = off;
                nextcountstate = no_count; // No counting if off
            end
            end
            default: begin
                nextstate = off; // Default state is off
                nextcountstate = no_count;
            end
        endcase
    end

    //counterlogic
    always@(posedge clk or posedge rst)
    begin
        if (rst) 
            count <= 5'b00000;
        else begin
            if(countstate == green_count)
                count <= Green_time;
            else if (countstate == red_count)
                count<= Red_time;
            else if (counterstate == yellow_count)
                count<=Yellow_time;
            else if (counterstate==no_count)
                count<=count;
            else if (counterstate==count_down) 
                count<=count-1'b1;
            else 
                count<=5'b00000;
        end

    end
            
    //output logic
    always@(posedge clk)//ns
    begin
        if( currstate==ns_green)
            colour1<=GREEN;
        else if(currstate==ns_yellow)
            colour1<=YELLOW;
        else if (currstate==off)
            colour1<=OFF;
        else 
            colour1<=RED;
    end

    always@(posedge clk)//we
    begin
        if(currstate==we_green )
            colour2<=GREEN;
        else if(currstate==we_yellow )
            colour2<=YELLOW;
        else if (currstate==off)
            colour2<=OFF;
        else 
            colour2<=RED;
    end

    always@(posedge clk)//ew
    begin
        if(currstate==ew_green)
            colour3<=GREEN;
        else if(currstate==ew_yellow)
            colour3<=YELLOW;
        else if (currstate==off)
            colour3<=OFF;
        else 
            colour3<=RED;
    end

    
    
endmodule
