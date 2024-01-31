insert into av30_simulacion.carta(
       id_proceso,
       rol,
       tipo_carta)
select s.id,
       p.rol,
       t.tipo_carta
  from avaluo30.v_ultima_simulacion s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       and p.tipo in ('RI', 'RP') 
       -- and p.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and p.cod_comuna = '01101'
  left join av30_simulacion.cuota_semestral c -- contribuciones simulacion
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.cuota = 1
  left join av30_catastro.cuota c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
       and c0.num_cuota = 1
  join av30_general.tipo_carta t
        on t.serie = eac.serie
       and t.es_futuro            = case when p.ano_vigencia_desde >= eac.ano then 1 else 0 end
       -- TODO: parametrizar 2734, que corresponde a $ 2000 en moneda 2018/1
       and t.es_afecto_simulacion = case when coalesce(c.total, 0) > 2734     then 1 else 0 end
       and (t.es_afecto_vigente       is null or (coalesce(t.es_afecto_vigente,       0) = case when coalesce(c0.total, 0) > 2734 then 1 else 0 end))
       and (t.alza_gradual_simulacion is null or (coalesce(t.alza_gradual_simulacion, 0) = case when c.alza_gradual_aplica = 1    then 1 else 0 end));
