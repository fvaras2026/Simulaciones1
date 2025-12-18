create table av30_alges.avaluo_predio (
    rol varchar(15) not null,
    avaluo_simple decimal(25,10),
    avaluo_pp decimal(25,10),
    avaluo_sii decimal(25),
    valor_muestra_uf decimal(25,10),
    valor_peso decimal(25,10),
    primary key (rol)
);
