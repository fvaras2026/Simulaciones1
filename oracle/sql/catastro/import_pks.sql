create or replace package avl_catastro.import_catastro_pkg as
    procedure import_catastro;

    procedure import_bienes_comunes;
    procedure import_giro;
    procedure import_lineas;
    procedure import_predios;
    procedure registra_superficie;
end import_catastro_pkg;
/
