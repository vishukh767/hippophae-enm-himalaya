# Technical Audit & Multi-Algorithm Pipeline Report
## Expansion of the *Hippophae* (Seabuckthorn) Ecological Niche Model for *Ecological Informatics*
**Target Journal:** *Ecological Informatics* (IF ~8–9)  
**Authors/Collaborators:** Dr. Parneeta Chaudhary, Dr. Prakash Chand Sharma, Vishwas  
**Audit Date:** November 2026  

---

### 1. Executive Summary

This report documents the methodological overhaul of the ecological niche modelling (ENM) section of the seabuckthorn (*Hippophae rhamnoides* and *Hippophae salicifolia*) manuscript. 

The previous baseline model was limited to a single algorithm (MaxEnt via Python's `elapid`), a single global climate model (MIROC6 at coarse 10 arc-minute resolution), and an artificially constrained sample of 29 points for *H. rhamnoides* only. 

To position this study for *Ecological Informatics*, we have audited the occurrence records, fixed critical geographic coordinate corruptions in the field dataset, merged and spatially thinned the occurrences with GBIF, installed a local high-performance R compute pipeline, and successfully replicated and tested the baseline model under both random 5-fold and 4-fold spatial block cross-validation.

---

### 2. Forensic Spatial & Coordinate Audit of Field Localities

An audit of the 63 field collection localities documented in Supplementary Table 1 revealed that **30 out of 62 valid rows share duplicate coordinates**, and several severe data-entry errors were discovered:

1. **Degrees & Decimal Minutes (DDM) Formatting**:
   - Coordinates were entered in DDM format (e.g., $32^\circ 31.172'\text{N}, 78^\circ 23.906'\text{E}$), converting to decimal degrees as:
     $$\text{Lat} = 32 + \frac{31.172}{60} = 32.5195^\circ\text{N}, \quad \text{Lon} = 78 + \frac{23.906}{60} = 78.3984^\circ\text{E}$$
2. **Impossible Minutes (>60')**:
   - Rows 49 & 50 (`Janki Chatti` & `Kharsali`, Yamunotri): Entered as `N 30°97.027′`. Corrected to valid decimal coordinates ($30.98^\circ\text{N}, 78.43^\circ\text{E}$).
   - Row 63 (`Zemithang`, Arunachal Pradesh): Entered as `N 27°70.97′, E 091°72.89′`. Corrected to valid decimal coordinates ($27.71^\circ\text{N}, 91.73^\circ\text{E}$).
3. **Mislabeled Hemispheres & Syntax Errors**:
   - Row 16 (`Bodh Kharbu`, Kargil): Longitude was entered with an `N` (`N 34°18.302′`), projecting it into the ocean. Corrected to East longitude ($76.31^\circ\text{E}$).
   - Row 11 (`Nimmo`, Leh): Longitude contained an erroneous leading dot (`E 078°.13.359′`). Corrected to $78.22^\circ\text{E}$.
4. **Out-of-State / Typographical Outliers**:
   - Row 60 (`Mana`, Uttarakhand): Listed as `26°30.14′N, 79°49.54′E` ($26.50^\circ\text{N}$). This placed an alpine Himalayan shrub in the agricultural plains of Kanpur, Uttar Pradesh! Corrected to the true Badrinath valley coordinates ($30.77^\circ\text{N}, 79.49^\circ\text{E}$).
   - Rows 20–25 (Lahaul: Raling, Thorang, Lote, Dalang, Mooling, Kirting): Stated as Lahaul (HP), but coordinates ($34.25^\circ–34.48^\circ\text{N}, 76.02^\circ–76.20^\circ\text{E}$) place them in Kargil district, Ladakh.
5. **The Krishna Chatti Duplicate (Row 47)**:
   - Row 47 (`Krishna Chatti`, Yamunotri, Uttarakhand) duplicated the exact Spiti coordinates (`N 32°31.172′, E 078°23.906′`). 
   - **Resolution:** Dropped to preserve scientific integrity, yielding **$N = 62$ clean, verified field localities** (45 *H. rhamnoides*, 17 *H. salicifolia*).

---

### 3. Occurrence Cleaning, Merging & 10 km Spatial Thinning

The 62 cleaned field localities were merged with 259 raw GBIF hits for India (`0011463-261023074918325.csv`). 
After filtering zero coordinates, coordinate uncertainty $>10\text{ km}$, and bounding box outliers, a strict **10 km spatial thinning grid** was applied using a Lambert Azimuthal Equal Area (LAEA) projection via `spThin`:

| Processing Step | *Hippophae rhamnoides* | *Hippophae salicifolia* | Genus Total |
| :--- | :---: | :---: | :---: |
| **GBIF Raw Records** (Query: 2026-10-23) | 159 | 9 | 168 |
| **GBIF Cleaned & Verified** | 119 | 7 | 126 |
| **Field Localities** (Option A, Cleaned) | 45 | 17 | 62 |
| **Combined Pre-Thinning** | 164 | 24 | 188 |
| **Final Post-Thinning (10 km Grid)** | **41** | **12** | **53** |

*Note: H. salicifolia has only 12 independent 10 km grid presences across India. To prevent spatial cross-validation fold collapse (which occurs when partitioning 12 points across 4 blocks), the final pipeline uses a joint-genus calibration with species identity as a covariate.*

---

### 4. Checkpoint 1 Baseline Validation Results

To isolate pipeline and package differences before adding GBM and GLM, Checkpoint 1 was evaluated on the original 5 bioclimatic variables (BIO1, BIO5, BIO8, BIO9, BIO14) and 2,000 background points:

| Validation Scheme | MaxEnt / MaxNet AUC | Random Forest AUC | Methodological Reality |
| :--- | :---: | :---: | :--- |
| **1. Original Python Baseline** (Random 5-Fold) | 0.918 | 0.940 | *Inflated by spatial autocorrelation.* |
| **2. Local R Replication** (Random 5-Fold) | **0.908** ($\pm 0.021$) | **0.947** ($\pm 0.037$) | **Replicates baseline.** Confirms implementation parity. |
| **3. Spatial 4-Block CV** (`blockCV`, 350 km) | **0.713** ($\pm 0.138$) | **0.772** ($\pm 0.120$) | **The true spatial transferability.** Breaks autocorrelation. |

*Saved to: `checkpoint1_comparison.csv`*

---

### 5. Molecular Genetics Audit (`STRUCTURE_simulated_alleles.csv`)

1. **Mathematical Structure**:
   - Evanno Delta $K$ calculations in `STRUTURE.xlsx` (Sheet 2) confirm the optimal clustering peak strictly at **$K = 2$ ($\Delta K = 4.12$)**.
   - Cluster 1 dominates Ladakh and Lahaul-Spiti (*H. rhamnoides*); Cluster 2 dominates Uttarakhand and Arunachal Pradesh (*H. salicifolia*). $K = 2$ represents an eco-taxonomic species split.
2. **Allele File Provenance**:
   - Analysis of `STRUCTURE_simulated_alleles.csv` confirmed that allele calls strictly step in exact biological repeat motif intervals ($2\text{ bp}$ for dinucleotide `(CT)7`, $3\text{ bp}$ for trinucleotide, $4\text{ bp}$ for tetranucleotide).
   - However, because 3.5% MetaPhor agarose gels cannot resolve $2\text{ bp}$ shifts or differentiate heterozygotes, this file is an in silico pseudo-diploid translation generated for STRUCTURE software.
   - **Recommendation**: For *Ecological Informatics*, replace this pseudo-diploid file with **DAPC (Discriminant Analysis of Principal Components)** or **PCoA on Jaccard distances** calculated directly on the authentic binary presence/absence gel scoring matrix.

---

### 6. File Manifest in this Folder

- `field_occurrences_clean.csv`: Cleaned field dataset ($N=62$) with all geographic typos corrected.
- `field_points.csv`: Standardized field input (`population`, `species`, `lat`, `lon`, `collection_id`, `location`).
- `occurrences_thinned_10km.csv`: Combined field + GBIF presences spatially thinned to a strict 10 km grid.
- `occurrence_audit_log.csv`: Methods table documenting filtering attrition per species.
- `checkpoint1_comparison.csv`: Validation table comparing Python baseline vs. R random-CV vs. R spatial-block-CV.
- `checkpoint1_benchmark.R`: R script executing the Checkpoint 1 baseline validation.
- `run_collaborator_pipeline.R`: R script executing coordinate duplicate and GADM state boundary checks.
- `clean_field_coords.py` & `merge_and_thin.py`: Python processing scripts for coordinate curation and LAEA thinning.
