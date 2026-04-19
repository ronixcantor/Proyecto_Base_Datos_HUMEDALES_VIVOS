const express = require("express");
const router = express.Router();
const reportDao = require("../dao/report.dao");

router.get("/", reportDao.getAll);
router.get("/:id", reportDao.getById);
router.post("/", reportDao.create);
router.patch("/:id/status", reportDao.updateStatus);
router.delete("/:id", reportDao.deleteById);

module.exports = router;
