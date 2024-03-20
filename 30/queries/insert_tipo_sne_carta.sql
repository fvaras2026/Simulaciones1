insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion)
values('tipo_sne',
       16,
       sysdate(),
       'modificacion columna tipo_sne en BRTMPCARE2.txt');
 
insert into av30_proceso.param_compuesto(
       nombre,
       eac,
       fecha_creacion,
       descripcion)
values('tipo_sne',
       17,
       sysdate(),
       'modificacion columna tipo_sne en BRTMPCARE2.txt');

-- tipo SNE en predios agricolas
insert into av30_param_predio.tipo_sne_carta(
       id_param,
       rol,
       tipo_sne_carta)
select 35, -- id param agricola
       prc.rol,
       case when cs1.bam_aplica = 1 then 4 else 1 end tipo_sne
  from av30_proceso.proceso sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
  join av30_proceso.eac eab
        on eab.eac = prc.eac_base 
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = prc.rol
  join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = sco.id
       and cs1.rol = prc.rol
       and cs1.cuota = 1
  join av30_param_predio.damnificado dmn
        on dmn.id_param = sco.id_param_damnificado
       and dmn.rol = prc.rol
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_cvm -- cambio moneda cuota vig minima a moneda actual
        on ipc_cvm.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc_cvm.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 where sco.id = 354
   and cs1.total >= pp.cuota_vigente_minima * coalesce(ipc_cvm.factor_actualizacion, 1) -- afecto
   and round(coalesce(ipc_sim.factor_actualizacion, 1) * ava.avaluo) < 200000000;

-- tipo SNE en predios SNE
insert into av30_param_predio.tipo_sne_carta(
       id_param,
       rol,
       tipo_sne_carta)
select 36,
       prc.rol,
       case when cs1.bam_aplica = 1 then 4 else prc.tipo_sne_carta + 5 end tipo_sne
  from av30_proceso.proceso sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
  join av30_proceso.eac eab
        on eab.eac = prc.eac_base 
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = prc.rol
  join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = sco.id
       and cs1.rol = prc.rol
       and cs1.cuota = 1
  join av30_param_predio.damnificado dmn
        on dmn.id_param = sco.id_param_damnificado
       and dmn.rol = prc.rol
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_cvm -- cambio moneda cuota vig minima a moneda actual
        on ipc_cvm.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc_cvm.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 where sco.id = 353
   and cs1.total >= pp.cuota_vigente_minima * coalesce(ipc_cvm.factor_actualizacion, 1) -- afecto
   and round(coalesce(ipc_sim.factor_actualizacion, 1) * ava.avaluo) < 200000000;

update av30_proceso.proceso s
   set id_param_tipo_sne_carta = 36
 where s.id = 353;

update av30_proceso.proceso s
   set id_param_tipo_sne_carta = 35
 where s.id = 354;
