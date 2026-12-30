import { Router } from 'express'
import * as sectionsController from '../controllers/sections-controller.js'

const router: Router = Router()

router.get('/api/sections', sectionsController.allSections)

export default router