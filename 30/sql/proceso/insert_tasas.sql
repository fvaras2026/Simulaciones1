use avaluo30;

delimiter ;
drop procedure if exists avaluo30.insert_tasas;   -- av30_proceso.tasa -> av30_proceso.tasas

delimiter //
create 
-- definer = jnavarro
procedure insert_tasas()
modifies sql data
begin
    delete from av30_proceso.tasas;

    insert into av30_proceso.tasas(
           eac,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2)
    select p1.eac,
           p1.cod_comuna,
           p1.cod_destino,
           p1.avaluo_desde avaluo1,
           p1.tasa tasa1,
           p1.avaluo_hasta avaluo2,
           p2.tasa tasa2
      from av30_proceso.tasa p1
      left join av30_proceso.tasa p2
            on p2.eac = p1.eac
           and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
           and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
           and p2.avaluo_desde = p1.avaluo_hasta

     where (p1.avaluo_hasta is null or p1.tasa > 0)                 
           -- descarta tramo destino con tasa 0
       and (coalesce(p1.cod_destino, '_') <> 'H' or p1.avaluo_hasta is not null)  
           -- descarta tramo habitacional max (pq es parte 2 de registro)
           ;
end;
//

delimiter ;
