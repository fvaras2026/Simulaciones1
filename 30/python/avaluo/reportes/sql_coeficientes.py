SQL_SELECT_COEFICIENTES = '''
select t.simulacion,
       t.descripcion,
       t.factor_ah                  cah,
       t.factor_altura              cal,
       t.factor_corrector_terreno   cct,
       t.factor_excepcion           cex,
       t.factor_frente_fondo        cff,
       t.factor_guia_terreno        cgt,
       t.factor_superficie          csu,
       c.factor_pisos               cca,
       c.factor_corrector_comercial ccc,
       c.factor_condicion           cce,
       c.factor_guia_comercial      ccm,
       c.factor_depreciacion        cde,
       c.factor_comuna              cgc,
       c.factor_otros               cot
  from (
select s.simulacion,
       s.descripcion,
       sum(case when t.factor_altura <> 1 then 1 else 0 end) factor_altura,
       sum(case when t.factor_ah <> 1 then 1 else 0 end) factor_ah,
       sum(case when t.factor_corrector_terreno <> 1 then 1 else 0 end) factor_corrector_terreno,
       sum(case when t.factor_excepcion <> 1 then 1 else 0 end) factor_excepcion,
       sum(case when t.factor_frente_fondo <> 1 then 1 else 0 end) factor_frente_fondo,
       sum(case when t.factor_guia_terreno <> 1 then 1 else 0 end) factor_guia_terreno,
       sum(case when t.factor_superficie <> 1 then 1 else 0 end) factor_superficie
  from (
select s.id_avaluo,
       s.simulacion,
       substr(s.descripcion, 1, 65) descripcion
  from av30_proceso.proceso s
 where s.eac = %(eac)s
   -- and s.simulacion between 0 and 99
 order by s.simulacion desc
 limit {num_simulaciones}) s
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
 group by 1, 2) t
  join (
select s.simulacion,
       sum(case when c.factor_comuna <> 1 then 1 else 0 end) factor_comuna,
       sum(case when c.factor_condicion <> 1 then 1 else 0 end) factor_condicion,
       sum(case when c.factor_corrector_comercial <> 1 then 1 else 0 end) factor_corrector_comercial,
       sum(case when c.factor_depreciacion <> 1 then 1 else 0 end) factor_depreciacion,
       sum(case when c.factor_guia_comercial <> 1 then 1 else 0 end) factor_guia_comercial,
       sum(case when c.factor_otros <> 1 then 1 else 0 end) factor_otros,
       sum(case when c.factor_pisos <> 1 then 1 else 0 end) factor_pisos
  from (
select s.id_avaluo,
       s.simulacion
  from av30_proceso.proceso s
 where s.eac = %(eac)s
   -- and s.simulacion between 0 and 99
 order by s.simulacion desc
 limit {num_simulaciones}) s
  left join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id_avaluo
 group by 1) c
        on c.simulacion = t.simulacion
 order by t.simulacion desc
''' 

HEADERS_COEFICIENTES = [
    'sim',
    'descripcion',
    'CAH',
    'CAL',
    'CCT',
    'CEX',
    'CFF',
    'CGT',
    'CSU',
    'CCA',
    'CCC',
    'CCE',
    'CCM',
    'CDE',
    'CGC',
    'COT'
]
