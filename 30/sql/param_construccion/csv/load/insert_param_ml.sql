-- TODO: llevar este scipt a archivos CSV!

-- clase construccion

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select cod_clase, 'AC' from av30_param_construccion.clase_construccion
 where cod_clase in ('A', 'G', 'GA', 'OA');
 
insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select cod_clase, 'AD' from av30_param_construccion.clase_construccion
 where cod_clase in ('F', 'GF');

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select cod_clase, 'AL' from av30_param_construccion.clase_construccion
 where cod_clase in ('C', 'GC');

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select cod_clase, 'HO' from av30_param_construccion.clase_construccion
 where cod_clase in ('B', 'GB', 'OB');

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select cod_clase, 'MA' from av30_param_construccion.clase_construccion
 where cod_clase in ('E', 'GE', 'GL', 'OE');

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml) values('K', 'PR');

insert into av30_param_construccion.clase_construccion_ml (cod_clase, cod_clase_ml)
select c.cod_clase, '*'
  from av30_param_construccion.clase_construccion c
  left join av30_param_construccion.clase_construccion_ml m on m.cod_clase = c.cod_clase
 where m.cod_clase is null;

-- destino

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml) values('C', 'C');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml)
select codigo, 'E' from av30_general.destino
 where codigo in ('D', 'E', 'G', 'Q', 'S');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml)
select codigo, 'H' 
  from av30_general.destino
 where codigo in ('H', 'L');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml)
select codigo, 'P' 
  from av30_general.destino
 where codigo in ('I', 'M', 'T');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml) values('LL', 'P');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml) values('O', 'O');

insert into av30_param_construccion.destino_ml(cod_destino, cod_destino_ml)
select d.codigo, '*'
  from av30_general.destino d
  left join av30_param_construccion.destino_ml m on m.cod_destino = d.codigo
 where d.codigo not in ('P', 'W', 'X')
   and m.cod_destino is null;

-- zona

insert into av30_param_construccion.zona_ml(cod_direccion_regional, cod_zona_ml)
select codigo, 'N' 
  from av30_general.direccion_regional
 where codigo in ('01', '02', '03', '04', '18');

insert into av30_param_construccion.zona_ml(cod_direccion_regional, cod_zona_ml)
select codigo, 'C' 
  from av30_general.direccion_regional
 where codigo in ('05', '06', '07');

insert into av30_param_construccion.zona_ml(cod_direccion_regional, cod_zona_ml)
select codigo, 'S' 
  from av30_general.direccion_regional
 where codigo in ('08', '09', '10', '17', '20');

insert into av30_param_construccion.zona_ml(cod_direccion_regional, cod_zona_ml)
select codigo, 'A' 
  from av30_general.direccion_regional
 where codigo in ('11', '12');
