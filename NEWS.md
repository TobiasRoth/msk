# msk 1.0.0

First stable release, delivered to the Federal Office for the Environment
(FOEN) at the end of the project. The functions are unchanged from
version 0.4.

* Import: `as_msk()` converts a flat species table (e.g. a MIDAT export) to
  the event/occurrence structure.
* Preparation: `add_taxon_group()` assigns taxa to groups (guilds).
* Event-level indicators: `calc_alphadiv()`, `calc_abundance()`.
* Group-level indicators: `calc_gammadiv()`, `calc_betadiv()`.
* Normalisation: `calc_indicator_index()` relates an indicator to a reference
  value (base = 100).
* All `calc_*()` functions calculate the indicators separately per taxon group
  via the `taxon_group` argument; `calc_indicator_index()` uses `by`.
* Example datasets `mzb` and `fisch`, vignette "Biodiversity_Indicators".
