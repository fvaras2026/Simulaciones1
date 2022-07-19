-- 18/07/2022:

alter table contribucion drop column es_afecto;
alter table contribucion drop column cuota8;
alter table contribucion drop column cuota8_ext;
alter table contribucion drop column cuota8_calc;
alter table contribucion drop column cuota_neta8;
alter table contribucion drop column cuota_neta8_ext;
alter table contribucion drop column cuota_neta8_calc;
alter table contribucion drop column cuota2;
alter table contribucion drop column cuota2_calc;
alter table contribucion drop column cuota_neta2;
alter table contribucion drop column cuota_neta2_calc;
alter table contribucion drop column cuota1;
alter table contribucion drop column cuota1_calc;
alter table contribucion drop column cuota_neta1_sin_bam;
alter table contribucion drop column cuota_neta1;
alter table contribucion drop column bam_aplica;
alter table contribucion drop column cuota_neta1_calc;
alter table contribucion drop column cuota_sobretasa;

alter table contribucion change column cuota_adicional cuota_adicional_calc decimal(20,0) not null;

alter table contribucion add cuota_neta1_calc decimal(20,0) as (    
        least(coalesce(cuota_sin_benef_alza_gradual, 0), coalesce(cuota_base, 0) * 1.25));
alter table contribucion add bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null then
                 0
            when cuota_neta1_calc + cuota_adicional_calc + cuota_sobretasa_calc <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) then
                 0
            else 1 
        end);
alter table contribucion add cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc end));
alter table contribucion add cuota_adicional decimal(20,0) as (
                 case when bam_aplica = 1 then cuota_adicional_bam else cuota_adicional_calc end);
alter table contribucion add cuota_sobretasa decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, 
                 case when bam_aplica = 1 then cuota_sobretasa_bam else cuota_sobretasa_calc end));
alter table contribucion add cuota1_calc decimal(20,0) as (cuota_neta1 + cuota_adicional + cuota_sobretasa);
alter table contribucion add cuota1 decimal(20,0) as (coalesce(cuota1_ext, cuota1_calc));
alter table contribucion add cuota_neta2_calc decimal(20,0) as (
           least(cuota_sin_benef_alza_gradual, coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1));
alter table contribucion add cuota_neta2 decimal(20,0) as (coalesce(cuota_neta2_ext, cuota_neta2_calc));
alter table contribucion add cuota2_calc decimal(20,0) as (cuota_neta2 + coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc));
alter table contribucion add cuota2 decimal(20,0) as (coalesce(cuota2_ext, cuota2_calc));
alter table contribucion add es_afecto decimal(1,0) as (case when cuota1 > 0 then 1 else 0 end);

-- 19/07/2022:

alter table predio add
    tipo_avaluo_exento_anterior varchar(5) as (
        case when avaluo_exento_anterior_calc = avaluo_exento_comuna_anterior then 'CMUNA'
             when avaluo_exento_anterior_calc = avaluo_exento_factor_anterior then 'FCTOR'
             when avaluo_exento_anterior_calc = avaluo_exento_partes_anterior then 'PARTE'
             when avaluo_exento_anterior_calc = avaluo_exento_habita_anterior then 'HBTCN'
             else 'OTRO' end);

alter table predio add
    tipo_avaluo_exento varchar(5) as (
        case when avaluo_exento_calc = avaluo_exento_comuna then 'CMUNA'
             when avaluo_exento_calc = avaluo_exento_factor then 'FCTOR'
             when avaluo_exento_calc = avaluo_exento_partes then 'PARTE'
             when avaluo_exento_calc = avaluo_exento_habitacional then 'HBTCN'
             when avaluo_exento_calc = avaluo_exento_total then 'TOTAL'
             else 'OTRO' end);
