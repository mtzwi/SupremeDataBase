# SupremeDataBase

Para usar la base de datos en localhost:
1. Descargar el repositorio del proyecto
2. Verificar que todos los archivos .sql esten en la misma carpeta.
3. Abrir CMD
4. Acceder a la carpeta donde se encuentra los scripts mediante el siguiente comando:
   cd /d "RUTA_DE_LA_CARPETA_DEL_PROYECTO"
5. Verificar que los archivos se encuentren en el directorio actual con dir.
6. Iniciar sesión en MySQL como root
7. Ejecutar el archivo orquestador desde la consola MySQL: SOURCE 00_orquestador.sql
8. Comprobar implementación con los siguientes comandos:
   USE SupremeDatabase;
  SHOW TABLES;
  SHOW FULL TABLES WHERE Table_type = 'VIEW';
  SHOW PROCEDURE STATUS WHERE Db = 'SupremeDatabase';
  SHOW TRIGGERS;
