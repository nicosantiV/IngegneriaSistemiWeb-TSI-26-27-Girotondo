import { type Request, type Response } from 'express'
import { connection } from '../utils/db.js'

export const allSections = async (_req: Request, res: Response) => {
  try {
    const [rows] = await connection.execute('SELECT id, name FROM sections')
    res.json(rows)
  } catch (error) {
    console.error(error)
    res.status(500).json({ error: 'Database error' })
  }
}