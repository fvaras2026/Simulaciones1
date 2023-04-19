-- diferencias por valor suelo (la causa se determino mirando)
insert into avaluo30.diferencia(
    id_proceso,
    rol,
    tipo,
    cod_comuna,
    tipo_linea,
    num_linea,
    sector,
    cod_clase,
    monto_diferencia,
    situacion)
select s.id,
       p.rol,
       p.tipo,
       p.cod_comuna,
       l.tipo,
       l.num_linea,
       l.sector,
       l.cod_clase,
       a.avaluo - l.avaluo,
       'diferencia debida presumiblemente a valor_suelo'
  from v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_suelo = 1
  join av30_simulacion.linea_suelo c
        on c.id_proceso = s.id 
	   and c.rol = a.rol
       and c.num_linea = a.num_linea
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.rol = a.rol
 where round(a.avaluo / l.avaluo, 4) <> 1;

-- diferencias en avaluo predio:
select round(a.avaluo / c.avaluo, 4),
       count(*)
  from v_ultima_simulacion s
  join av30_catastro.predio c
        on c.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = c.rol
  left join avaluo30.diferencia d
        on d.rol = c.rol
 where d.rol is null
 -- where not round(a.avaluo / c.avaluo, 4) between 0.9 and 1.1
 group by 1
 order by 2 desc, 1;
