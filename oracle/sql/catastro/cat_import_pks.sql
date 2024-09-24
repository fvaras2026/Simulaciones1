create or replace package avl_catastro.cat_import as
    procedure import_catastro;

    procedure import_bienes_comunes;
    procedure import_giro;
    procedure import_lineas;
    procedure import_predios;
end cat_import;
/
