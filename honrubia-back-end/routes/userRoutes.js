const express = require('express');
// import functions
const { getUsers, createUser, updateUser, deleteUser, loginUser, getUserProfile } = require('../controllers/userController');
const auth = require('../middleware/auth');

const router = express.Router();

router.route('/').get(getUsers).post(createUser);

router.route('/:id').put(updateUser).delete(deleteUser);

router.post('/login', loginUser);

router.get('/profile', auth, getUserProfile);

module.exports = router;