const express = require("express");
const router = express.Router();
const wetlandDao = require("../dao/wetland.dao");

router.get("/", wetlandDao.getAll);
router.get("/:id", wetlandDao.getById);
router.patch("/:id/status", wetlandDao.updateStatus);

module.exports = router;
