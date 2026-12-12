# ENM pipeline: Hippophae rhamnoides + H. salicifolia, Indian Himalaya
# STATUS: UNTESTED. Written without R or biomod2 access. Written for biomod2 >= 4.2;
# check argument names against your installed version (?BIOMOD_Modeling) before running.
# Each stage saves to outputs/ so you can resume. Lines marked TODO need data or a decision.

suppressPackageStartupMessages({
  library(terra); library(sf); library(dplyr)
  library(rgbif); library(CoordinateCleaner); library(usdm)
  library(geodata); library(biomod2)
})

cfg <- list(
  species  = c("Hippophae rhamnoides", "Hippophae salicifolia"),
  bio_keep = paste0("bio", c(1, 2, 3, 4, 6, 7, 9, 12, 13, 14, 15, 19)),  # brief's list; re-test VIF in stage 2
  vif_max  = 5,
  thin_km  = 10,
  n_pa_sets = 3, n_pa = 1000,
  algos    = c("MAXNET", "RF", "GBM", "GLM"),   # use "MAXENT" only if maxent.jar is installed
  gcms     = c("MIROC6", "ACCESS-CM2", "MPI-ESM1-2-HR"),  # one GCM is a weak point; 3+ recommended
  ssps     = c("245", "585"),
  ext      = c(72, 98, 26, 37),  # xmin, xmax, ymin, ymax. TODO: justify calibration area in Methods
  seed     = 42
)
dir.create("outputs", showWarnings = FALSE)
laea <- "+proj=laea +lat_0=30 +lon_0=85 +datum=WGS84 +units=m"

# ---- Stage 1: occurrence records (log every count for the Methods section) ----
gbif <- bind_rows(lapply(cfg$species, function(sp) {
  d <- occ_data(scientificName = sp, country = "IN", hasCoordinate = TRUE, limit = 5000)$data
  data.frame(species = sp, lon = d$decimalLongitude, lat = d$decimalLatitude)
}))
cat("GBIF query date:", format(Sys.Date()), "\n")           # report this date in the paper
n_raw <- nrow(gbif)
gbif  <- distinct(gbif[complete.cases(gbif), ])
gbif  <- clean_coordinates(gbif, lon = "lon", lat = "lat", species = "species",
                           tests = c("centroids", "equal", "zeros", "capitals", "institutions"),
                           value = "clean")
# TODO: rbind the field-collected coordinates once Dr. Chaudhary sends the file (same 3 columns)
thin <- function(d, km) {                                    # one record per km x km cell, per species
  xy <- st_coordinates(st_transform(st_as_sf(d, coords = c("lon", "lat"), crs = 4326), laea))
  d[!duplicated(data.frame(d$species, floor(xy[, 1] / (km * 1000)), floor(xy[, 2] / (km * 1000)))), ]
}
occ <- thin(gbif, cfg$thin_km)
cat("raw:", n_raw, "| cleaned:", nrow(gbif), "| thinned:", nrow(occ), "\n")
write.csv(occ, "outputs/occ_thinned.csv", row.names = FALSE)

# ---- Stage 2: predictors + VIF ----
clim <- worldclim_global(var = "bio", res = 2.5, path = "data")
names(clim) <- paste0("bio", 1:19)
clim <- crop(clim, ext(cfg$ext))
vals <- terra::extract(clim, occ[, c("lon", "lat")])[, -1]
v    <- vifstep(vals[, cfg$bio_keep], th = cfg$vif_max)       # TODO: report the full VIF table
print(v)
bio_final <- v@results$Variables
env_cur   <- clim[[bio_final]]

# ---- Stage 3: future layers (match names and resolution to the current stack) ----
fut_wc <- list()
for (g in cfg$gcms) for (s in cfg$ssps) {
  r <- cmip6_world(model = g, ssp = s, time = "2041-2060", var = "bioc", res = 2.5, path = "data")
  names(r) <- paste0("bio", 1:19)
  fut_wc[[paste(g, s, sep = "_ssp")]] <- crop(r, ext(cfg$ext))[[bio_final]]
}
# TODO: Copernicus C3S layers. Download via the CDS API, then build bioclim, crop, and
# resample(..., env_cur[[1]]). Confirm the C3S product and its GCMs first: if they are the
# same GCMs as WorldClim, the two sources test downscaling only, not model agreement.
fut_c3s <- list()

# ---- Stage 4: biomod2 models, spatial-block CV, evaluation (AUC, TSS, CBI) ----
run_enm <- function(sp) {
  xy  <- occ[occ$species == sp, c("lon", "lat")]
  tag <- gsub(" ", "_", sp)
  dat <- BIOMOD_FormatingData(resp.name = tag, resp.var = rep(1, nrow(xy)), resp.xy = xy,
           expl.var = env_cur, PA.nb.rep = cfg$n_pa_sets, PA.nb.absences = cfg$n_pa,
           PA.strategy = "random", dir.name = "outputs")
  # strat = "both" should give 4 spatial folds in biomod2; verify in ?bm_CrossValidation.
  # Fallback: build folds with blockCV::cv_spatial(k = 4) and pass CV.strategy = "user.defined".
  mod <- BIOMOD_Modeling(dat, modeling.id = "v1", models = cfg$algos,
           CV.strategy = "strat", CV.strat = "both", OPT.strategy = "default",
           metric.eval = c("TSS", "ROC", "BOYCE"), var.import = 3, seed.val = cfg$seed)
  ev <- get_evaluations(mod) |>
    group_by(algo, metric.eval) |>
    summarise(mean = mean(validation, na.rm = TRUE), sd = sd(validation, na.rm = TRUE), .groups = "drop")
  write.csv(ev, paste0("outputs/", tag, "_comparison_table.csv"), row.names = FALSE)   # deliverable 1
  write.csv(get_variables_importance(mod), paste0("outputs/", tag, "_varimp.csv"), row.names = FALSE)
  list(dat = dat, mod = mod, tag = tag)
}

# CHECKPOINT 1: run MaxEnt + RF only, with the SAME five variables as the old model
# (BIO1, 5, 8, 9, 14), to confirm the pipeline reproduces the old AUC before adding more.
# Old 5-fold results: MaxEnt mean AUC 0.918, RF 0.940 (cv_results.csv).

# ---- Stage 5: ensemble + projections (current and future) ----
project_all <- function(fit) {
  em <- BIOMOD_EnsembleModeling(fit$mod, models.chosen = "all", em.algo = c("EMmean", "EMwmean"),
          metric.select = "TSS", metric.select.thresh = 0.7, metric.eval = c("TSS", "ROC", "BOYCE"))
  cur <- BIOMOD_Projection(fit$mod, new.env = env_cur, proj.name = "current", models.chosen = "all")
  ens_cur <- BIOMOD_EnsembleForecasting(em, bm.proj = cur, proj.name = "current_ens", models.chosen = "all")
  fut <- lapply(names(fut_wc), function(k) {
    p <- BIOMOD_Projection(fit$mod, new.env = fut_wc[[k]], proj.name = paste0("wc_", k), models.chosen = "all")
    BIOMOD_EnsembleForecasting(em, bm.proj = p, proj.name = paste0("wc_", k, "_ens"), models.chosen = "all")
  })
  list(em = em, cur = ens_cur, fut = fut)
}
# TODO: repeat the fut loop over fut_c3s once those layers exist. Check extrapolation with MESS.

# ---- Stage 6: range shift (cutoff from the ensemble's TSS-optimal threshold) ----
range_shift <- function(cur_r, fut_r, cutoff) {
  code <- (cur_r >= cutoff) * 1 + (fut_r >= cutoff) * 2     # 0 absent, 1 loss, 2 gain, 3 stable
  freq(code)                                                  # km2 per class = count x cell area
}

# ---- Stage 7: link to population genetics (descriptive only) ----
# TODO: pop_coords.csv with population, lon, lat; crosswalk to Pop_ID in the allele file.
# pop   <- read.csv("pop_coords.csv")
# suit  <- terra::extract(<current ensemble raster>, pop[, c("lon", "lat")])
# merge with He, PIC, STRUCTURE cluster, then report the table and the map. Do not run a
# correlation on ~5 populations and call it a finding.

for (sp in cfg$species) { fit <- run_enm(sp); res <- project_all(fit) }
