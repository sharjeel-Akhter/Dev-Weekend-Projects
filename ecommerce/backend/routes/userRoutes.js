const authenticate = require('../middlewares/authenticate')
const authorize = require('../middlewares/authorize')

const express = require('express')
const router = express.Router()

const {registerUser, getUser, loginUser} = require('../controllers/userController')

router.post('/register', registerUser)
router.get('/getUsers',authenticate, authorize, getUser)
router.post('/login', loginUser)
// router.post('/logout', logoutUser)

module.exports = router