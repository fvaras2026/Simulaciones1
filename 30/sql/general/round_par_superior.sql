use avaluo30;

delimiter ;
drop function if exists avaluo30.round_par_superior;

delimiter //

create 
-- definer = jnavarro 
function round_par_superior(
    p_num int
) returns boolean
reads sql data
begin
    return p_num + mod(p_num, 2);
end;
//

delimiter ;
