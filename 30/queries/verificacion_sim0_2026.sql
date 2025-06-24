-- valores generales simulaciones
select s.id,
       count(*),
       sum(a.avaluo),
       sum(e.avaluo_exento),
       sum(cs.total)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol
  left join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and cs.cuota = 1
 group by 1
 order by 1;

-- valores generales factores construccion
select s.id,
       count(*),
       sum(l.factor_comuna),
       sum(lc.factor_comuna),
       sum(l.factor_condicion),
       sum(lc.factor_condicion),
       sum(l.factor_corrector_comercial),
       sum(lc.factor_corrector_comercial),
       sum(l.factor_depreciacion),
       sum(lc.factor_depreciacion),
       sum(l.factor_guia_comercial),
       sum(lc.factor_guia_comercial),
       sum(l.factor_otros),
       sum(lc.factor_otros)
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
	   and l.rol = p.rol
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo
	   and lc.rol = p.rol
 where s.id = 82
 group by 1
 order by 1;

insert into avaluo30.dif_sim0_avaluo_linea (
    id_proceso,
    rol,
    tipo_linea,
    num_linea,
    diferencia
)
select s.id,
       p.rol,
       l.tipo,
       l.num_linea,
       'coef depreciacion'
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
	   and l.rol = p.rol
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo
	   and lc.rol = p.rol
       and lc.num_linea = l.num_linea
 where s.id = 87
   and coalesce(lc.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1);
