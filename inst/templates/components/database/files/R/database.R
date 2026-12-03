connect_database <- function(dsn = Sys.getenv("ARCHETYPER_DSN"),
                             uid = Sys.getenv("ARCHETYPER_UID"),
                             pwd = Sys.getenv("ARCHETYPER_PWD")) {
  if (!requireNamespace("DBI", quietly = TRUE) || !requireNamespace("odbc", quietly = TRUE)) {
    stop("Packages `DBI` and `odbc` are required for database connections.")
  }
  if (!nzchar(dsn)) stop("Set `ARCHETYPER_DSN` or pass `dsn` explicitly.")
  DBI::dbConnect(odbc::odbc(), dsn = dsn, uid = uid, pwd = pwd)
}
