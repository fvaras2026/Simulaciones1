insert into av30_simulacion.exencion_habitacional(id_proceso)
select id
  from av30_proceso.proceso s
 where s.simulacion >= 0;

-- para simulacion 0,
-- consideramos como exencion habitacional simulacion la del EAC 14 (2022),
-- y como exencion habitacional vigente la del EAC 11 (2018),
-- como ocurrio en la simulacion real que se esta replicando

-- registramos exencion habitacional vigente = exencion habitacional EAC 11, NAG 2018, moneda 2022/1
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_vigente = 38724849; 

-- exencion habitacional sim 0 = exencion habitacional EAC 14, NAG 2022, moneda 2022/1
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_simulacion = 47360490
 where id_proceso = 23; 

-- avaluo habitacional sim 0 = sum(avaluo vigente)
update av30_simulacion.exencion_habitacional
   set avaluo_habitacional_simulacion = (
       select sum(p.avaluo)
         from av30_proceso.proceso s
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro
              and p.ano_vigencia_desde <= 2022 
              and p.cod_destino = 'H'
        where s.simulacion = 0
       )
 where id_proceso = 23;

-- avaluo habitacional vigente = avaluo habitacional sim 0 / factor
update av30_simulacion.exencion_habitacional
   set avaluo_habitacional_vigente = avaluo_habitacional_simulacion 
                                   * exencion_habitacional_vigente 
                                   / exencion_habitacional_simulacion
 where id_proceso = 23;

-- replicamos avaluo habitacional vigente para otras simulaciones
update av30_simulacion.exencion_habitacional s
  join av30_simulacion.exencion_habitacional s0
        on s0.id_proceso = 23
   set s.avaluo_habitacional_vigente = s0.avaluo_habitacional_vigente
 where s.id_proceso in (26, 28, 29, 30, 34, 35, 37, 38, 39);

-- ****************************************************
-- desde que esta calculado avaluo habitacional vigente
update av30_simulacion.exencion_habitacional
   set avaluo_habitacional_vigente = 190984643092307,
       exencion_habitacional_vigente = 38724849
 where avaluo_habitacional_vigente is null
    or exencion_habitacional_vigente is null;

-- calculamos el avaluo habitacional simulacion para simulaciones >= 1; 
-- lo hacemos de a una por la gran cantidad de predios
update av30_simulacion.exencion_habitacional e
   set avaluo_habitacional_simulacion = (
       select sum(a.avaluo)
         from av30_proceso.proceso s
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro
              and p.ano_vigencia_desde <= 2022 
              and p.cod_destino = 'H'
         join av30_simulacion.predio_avaluo a 
               on a.id_proceso = s.id 
              and a.rol = p.rol 
		where s.id = e.id_proceso
       )
 where e.id_proceso = 26;

-- calculamos exencion habitacional simulacion a partir de exencion habitacional vigente,
-- con el mismo crecimiento del avaluo habitacional
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_simulacion = exencion_habitacional_vigente 
                                        * avaluo_habitacional_simulacion 
                                        / avaluo_habitacional_vigente
 where exencion_habitacional_simulacion is null;
