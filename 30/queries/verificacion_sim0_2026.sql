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

-- cantidad de lineas
select l.tipo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
 where s.id = 92
 group by 1
 order by 1;

-- lineas
select l.tipo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.id = 93
 group by 1
 order by 1;

-- factores terreno
select sum(case when coalesce(l.factor_altura, 1)            <> coalesce(lt.factor_altura, 1)            then 1 else 0 end) dif_f_altura,
       sum(case when coalesce(l.factor_ah, 1)                <> coalesce(lt.factor_ah, 1)                then 1 else 0 end) dif_f_ah,
       sum(case when coalesce(l.factor_corrector_terreno, 1) <> coalesce(lt.factor_corrector_terreno, 1) then 1 else 0 end) dif_f_corrector_terreno,
       sum(case when coalesce(l.factor_excepcion, 1)         <> coalesce(lt.factor_excepcion, 1)         then 1 else 0 end) dif_f_excepcion,
       sum(case when coalesce(l.factor_frente_fondo, 1)      <> coalesce(lt.factor_frente_fondo, 1)      then 1 else 0 end) dif_f_frente_fondo,
       sum(case when coalesce(l.factor_guia_terreno, 1)      <> coalesce(lt.factor_guia_terreno, 1)      then 1 else 0 end) dif_f_guia_terreno,
       sum(case when coalesce(l.factor_superficie, 1)        <> coalesce(lt.factor_superficie, 1)        then 1 else 0 end) dif_f_superficie
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = l.rol
       and lt.num_linea = l.num_linea
 where s.id = 92;

-- factor frente fondo
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
       and l.factor_frente_fondo <> 1
 where s.id = 92;

select l.rol,
       l.num_linea,
       l.frente,
       l.fondo_ext fondo,
       l.fondo_calc,
       l.cuoc_frente_fondo,
       l.factor_frente_fondo,
       lt.factor_frente_fondo
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = l.rol
       and lt.num_linea = l.num_linea
 where s.id = 92
   and coalesce(l.factor_frente_fondo, 1) <> coalesce(lt.factor_frente_fondo, 1)
 limit 100;

-- factor superficie
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
       and l.factor_superficie <> 1
 where s.id = 92;

select l.rol,
       l.num_linea,
       l.cod_ah,
       p.superficie_agregada,
       l.factor_superficie,
       lt.factor_superficie
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea
 where s.id = 92
   and coalesce(l.factor_superficie, 1) <> coalesce(lt.factor_superficie, 1)
 limit 100;

-- avaluo de lineas de terreno
select sum(case when abs(a.avaluo - l.avaluo) <= 1 then 1 else 0 end) iguales,
       sum(case when abs(a.avaluo - l.avaluo) <= 1 then 0 else 1 end) diferentes
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.id = 92;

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
       'coef frente fondo'
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
	   and l.rol = p.rol
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
	   and lt.rol = p.rol
       and lt.num_linea = l.num_linea
 where s.id = 93
   and coalesce(lt.factor_frente_fondo, 1) <> coalesce(l.factor_frente_fondo, 1);

select count(*)
  from avaluo30.dif_sim0_avaluo_linea cct
  left join avaluo30.dif_sim0_avaluo_linea cff
        on cff.id_proceso = 93
       and cff.diferencia = 'coef frente fondo'
       and cff.rol = cct.rol
       and cff.tipo_linea = cct.tipo_linea
       and cff.num_linea = cct.num_linea
  left join avaluo30.dif_sim0_avaluo_linea cs
        on cs.id_proceso = 93
       and cs.diferencia = 'coef superficie'
       and cs.rol = cct.rol
       and cs.tipo_linea = cct.tipo_linea
       and cs.num_linea = cct.num_linea
 where cct.id_proceso = 93
   and cct.diferencia = 'coef corrector terreno'
   and cff.rol is null
   and cs.rol is null;

-- dif avaluo
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join avaluo30.dif_sim0_avaluo_linea d
        on d.id_proceso = s.id_avaluo
       and d.rol = l.rol 
       and d.tipo_linea = l.tipo
       and d.num_linea = l.num_linea
 where s.id = 93
   and abs(a.avaluo - l.avaluo) > 1
   and d.rol is null;

select l.rol,
       l.num_linea,
       l.factor_frente_fondo,
       lt.factor_frente_fondo
  from av30_proceso.proceso s
  join avaluo30.dif_sim0_avaluo_linea d
        on d.id_proceso = s.id
       and d.diferencia like '%frente fondo'
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = d.rol
       and l.tipo = d.tipo_linea
       and l.num_linea = d.num_linea
       and l.factor_frente_fondo <> 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = d.rol
       and lt.num_linea = d.num_linea
 where s.id = 93
 limit 100;

select count(*)
  from av30_proceso.proceso s
  join avaluo30.dif_sim0_avaluo_linea d
        on d.id_proceso = s.id
       and d.diferencia like '% frente fondo'
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = d.rol
       and l.tipo = d.tipo_linea
       and l.num_linea = d.num_linea
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = d.rol
       and lt.num_linea = d.num_linea
 where s.id = 93
   and l.fondo_ext is null
   and l.factor_frente_fondo = 1
   and l.fondo_calc > 0;

-- factores construccion
select sum(case when coalesce(l.factor_comuna, 1)              <> coalesce(lc.factor_comuna, 1)              then 1 else 0 end) dif_f_comuna,
       sum(case when coalesce(l.factor_condicion, 1)           <> coalesce(lc.factor_condicion, 1)           then 1 else 0 end) dif_f_condicion,
       sum(case when coalesce(l.factor_corrector_comercial, 1) <> coalesce(lc.factor_corrector_comercial, 1) then 1 else 0 end) dif_f_corrector_comercial,
       sum(case when coalesce(l.factor_depreciacion, 1)        <> coalesce(lc.factor_depreciacion, 1)        then 1 else 0 end)factor_depreciacion,
       sum(case when coalesce(l.factor_guia_comercial, 1)      <> coalesce(lc.factor_guia_comercial, 1)      then 1 else 0 end) dif_f_guia_comercial,
       sum(case when coalesce(l.factor_otros, 1)               <> coalesce(lc.factor_otros, 1)               then 1 else 0 end) dif_f_otros
  from av30_proceso.proceso s
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo
       and lc.rol = l.rol
       and lc.num_linea = l.num_linea
 where s.id = 93;

select count(*) 
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
	   and l.rol = p.rol
 where s.id = 93
   and l.factor_depreciacion <> 1;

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
 where s.id = 93
   and coalesce(lc.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1);

-- dif avaluo
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join avaluo30.dif_sim0_avaluo_linea d
        on d.id_proceso = s.id_avaluo
       and d.rol = l.rol 
       and d.tipo_linea = l.tipo
       and d.num_linea = l.num_linea
 where s.id = 93
   and abs(a.avaluo - l.avaluo) > 1
   and d.rol is null;

-- predios
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
 where s.id = 93;

select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
 where s.id = 93
   and abs(a.avaluo - p.avaluo) > 1000;

insert into avaluo30.dif_sim0_avaluo_predio(
    id_proceso,
    rol,
    diferencia
)
select distinct 
       s.id,
       l.rol,
       'diferencia en terreno'
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1 
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.id = 93
   and abs(a.avaluo - l.avaluo) > 1;

insert into avaluo30.dif_sim0_avaluo_predio(
    id_proceso,
    rol,
    diferencia
)
select distinct 
       s.id,
       l.rol,
       'diferencia en construccion'
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.id = 93
   and abs(a.avaluo - l.avaluo) > 1;

select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
 where s.id = 93
   and abs(a.avaluo - p.avaluo) > 1000;

select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
  left join avaluo30.dif_sim0_avaluo_predio d
        on d.id_proceso = s.id_avaluo
       and d.rol = p.rol 
 where s.id = 93
   and abs(a.avaluo - p.avaluo) > 1000
   and d.rol is null;
