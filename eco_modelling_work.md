# **ECOLOGICAL MODELLING WORK**

Communication from Dr. Parneeta Chaudhary detailing the multi-algorithm comparative modelling framework for the *Hippophae* (seabuckthorn) manuscript expansion.

# **1\. Context & Objective**

* **Target Journal:** *Ecological Informatics* (Impact Factor \~8–9)  
* **Objective:** Expand the existing Species Distribution / Ecological Niche Modelling (ENM) section of the seabuckthorn manuscript into a multi-algorithm comparative model framework.

# **2\. Reference Studies & Identified Gaps**

| Reference Study | Scope & Focus | Methodology | Identified Knowledge Gaps |
| :---- | :---- | :---- | :---- |
| **Dhyani et al. 2018***Ecol. Inform.* | *H. salicifolia*, Central Himalayas only | MaxEnt only | Single algorithm, single species, narrow geographic scope, no genetic integration. |
| **Chinese Pest-Climate Study, 2025***Agronomy / MDPI* | *H. rhamnoides*, China | MaxEnt only, pest overlap focus | Single algorithm, no genetic data, different geographic focus. |
| **Global Hippophae Study, 2025***Trop. Ecol. / Springer* | Genus-wide scale | MaxEnt only | Single algorithm, lacks regional India-specific resolution, no genetic integration. |
| **H. rhamnoides ssp. turkestanica ML Study, 2025***Front. For. Glob. Change* | Single subspecies, general Himalaya | Single ML algorithm | Single algorithm, covers only one subspecies, no genetic integration. |
| **Four Subspecies China Study***PMC* | Four *H. rhamnoides* subspecies, China | MaxEnt only | Single algorithm, restricted to China geography, lacks genetic integration. |

# **3\. Key Differentiators & Novelties**

* **Multi-Algorithm Ensemble:** Implementation of a robust comparative suite combining MaxEnt, Random Forest (RF), Gradient Boosting Machine (GBM), Generalized Linear Model (GLM), and an overall ensemble consensus.  
* **Taxonomic Coverage:** Dual-species inclusion covering both *Hippophae rhamnoides* and *Hippophae salicifolia*.  
* **Geographic Extent:** Comprehensive coverage of the entire Indian Himalayan Region (IHR), spanning from Ladakh to Arunachal Pradesh.  
* **Climate Projections:** Dual independent climate data pipelines utilizing WorldClim and Copernicus Climate Change Service (C3S) for future scenario modeling.  
* **Interdisciplinary Integration:** Complete synthesis of ENM outputs with empirical Simple Sequence Repeat (SSR) population genetics and morphological dataset findings to link ecological niche suitability with observed population structure.

# **4\. Rigor & Methodological Requirements**

## **Performance Metrics**

Model performance must be evaluated and explicitly reported for every individual algorithm and final ensemble using:

* Area Under the Receiver Operating Characteristic Curve (**AUC**)  
* True Skill Statistic (**TSS**)  
* Continuous Boyce Index (**CBI**)

## **Validation Scheme**

* **Spatial Block Cross-Validation:** Implement a 4-fold spatial block cross-validation strategy to explicitly prevent spatial autocorrelation from artificially inflating performance metrics.

## **Data Preparation & Thinning**

* **Occurrence Records:** Rigorously document the exact GBIF query date. Apply duplicate coordinate removal, spatial error filtering, and spatial thinning to a strict 10 km grid resolution to minimize sampling bias.

## **Ecological Rationale**

* **Biological Justification:** Provide explicit physiological context for top predictor variables (e.g., thermal thresholds, extreme temperature metrics) as they pertain to a cold-arid, actinorhizal, nitrogen-fixing shrub.

# **5\. Data Sources & Technical Settings**

* **Occurrence Data:** Cleaned and spatially thinned (10 km) GBIF occurrence records for *Hippophae* within India.  
* **Bioclimatic Variables:** WorldClim v2.1 at 2.5 arc-minute resolution. Predictor selection filtered via Variance Inflation Factor (VIF) analysis:  
  * BIO1 (Annual Mean Temperature)  
  * BIO2 (Mean Diurnal Range)  
  * BIO3 (Isothermality)  
  * BIO4 (Temperature Seasonality)  
  * BIO6 (Min Temperature of Coldest Month)  
  * BIO7 (Temperature Annual Range)  
  * BIO9 (Mean Temperature of Driest Quarter)  
  * BIO12 (Annual Precipitation)  
  * BIO13 (Precipitation of Wettest Month)  
  * BIO14 (Precipitation of Driest Month)  
  * BIO15 (Precipitation Seasonality)  
  * BIO19 (Precipitation of Coldest Quarter)  
* **Future Climate Projections:** Copernicus C3S dataset for the 2041–2060 window, modeling Shared Socioeconomic Pathways SSP2-4.5 and SSP5-8.5.  
* **Software Environment:** R computational environment utilizing the `biomod2` package framework.

# **6\. Key Checkpoints & Deliverables**

## **Milestone Checkpoints**

1. **Checkpoint 1:** Successfully reproduce baseline AUC results (\~0.92–0.94) utilizing initial MaxEnt \+ Random Forest runs.  
2. **Checkpoint 2:** Complete full multi-algorithm ensemble modeling incorporating both WorldClim and Copernicus C3S climate sources across all future scenarios.

## **Final Deliverables**

* **Algorithm Comparison Table:** Comprehensive summary reporting AUC, TSS, and CBI metrics across all algorithms and ensemble runs.  
* **Current Suitability Maps:** High-resolution maps generated per individual algorithm alongside consensus ensemble projections.  
* **Future Suitability Maps:** Projected distribution shifts under SSP2-4.5 and SSP5-8.5 for both WorldClim and Copernicus datasets.  
* **Range-Shift Maps:** Quantified spatial loss, gain, and stable habitat maps highlighting range contraction or expansion dynamics.

