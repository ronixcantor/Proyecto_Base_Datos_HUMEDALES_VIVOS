const express = require("express");
const router = express.Router();
const speciesDao = require("../dao/species.dao");

router.get("/", speciesDao.getAll);
router.get("/wetland/:wetlandId", speciesDao.getByWetland);
router.post("/", speciesDao.create);

module.exports = router;
