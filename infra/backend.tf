/*
Remote state backend
--------------------
S3 backend settings are intentionally left empty here and provided externally
(CLI flags, backend config files, or automation) per environment.
*/

terraform {
  backend "s3" {}
}
