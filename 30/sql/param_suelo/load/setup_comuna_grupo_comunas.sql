insert into av30_param_suelo.comuna_grupo_comunas(
       id_proceso,
       cod_comuna,
       cod_grupo_comunas)
select -1,
       codigo,
       '1'
  from av30_general.comuna
 where nombre in ('ALTO HOSPICIO',
                  'ANTOFAGASTA',
                  'ARICA',
                  'CALAMA',
                  'CONCEPCION',
                  'COPIAPO',
                  'COQUIMBO',
                  'CHILLAN',
                  'HUALPEN',
                  'IQUIQUE',
                  'LA FLORIDA',
                  'LA SERENA',
                  'LAS CONDES',
                  'LOS ANGELES',
                  'MAIPU',
                  'OSORNO',
                  'PENALOLEN',
                  'PUENTE ALTO',
                  'PUERTO MONTT',
                  'PUNTA ARENAS',
                  'QUILPUE',
                  'RANCAGUA',
                  'SAN BERNARDO',
                  'TALCA',
                  'TALCAHUANO',
                  'TEMUCO',
                  'VALDIVIA',
                  'VALPARAISO',
                  'VINA DEL MAR')
 order by codigo;
commit;
