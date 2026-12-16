---checking if full text is installed
SELECT
    SERVERPROPERTY('ServerName') AS ServerName,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('IsFullTextInstalled') AS IsFullTextInstalled;

---checking number of catalogs, usage and if indexes are using full text 
SELECT
    DB_NAME() AS DatabaseName,
    fc.name AS CatalogName,
    fc.is_default,
    fc.is_accent_sensitivity_on,
    fc.fulltext_catalog_id,
    fi.object_id,
    OBJECT_SCHEMA_NAME(fi.object_id) AS SchemaName,
    OBJECT_NAME(fi.object_id) AS TableName,
    fi.is_enabled,
    fi.change_tracking_state_desc,
    fi.has_crawl_completed,
    fi.crawl_type_desc,
    fi.crawl_start_date,
    fi.crawl_end_date
FROM sys.fulltext_catalogs fc
LEFT JOIN sys.fulltext_indexes fi
    ON fc.fulltext_catalog_id = fi.fulltext_catalog_id
ORDER BY fc.name, SchemaName, TableName;

---check if indexing is not running
SELECT
    DB_NAME(database_id) AS DatabaseName,
    OBJECT_SCHEMA_NAME(table_id, database_id) AS SchemaName,
    OBJECT_NAME(table_id, database_id) AS TableName,
    population_type_description,
    status_description,
    start_time,
    DATEADD(SECOND, DATEDIFF(SECOND, start_time, GETDATE()), 0)
        AS PopulationStart
FROM sys.dm_fts_index_population;

---check sizes of full text indexes
SELECT
    DB_NAME() AS DatabaseName,
    OBJECT_NAME(table_id) AS TableName,
    SUM(row_count) AS IndexedRows,
    SUM(data_size) / 1024.0 / 1024.0 AS IndexSizeMB,
    COUNT(*) AS FragmentCount
FROM sys.fulltext_index_fragments
GROUP BY table_id
ORDER BY IndexSizeMB DESC;
