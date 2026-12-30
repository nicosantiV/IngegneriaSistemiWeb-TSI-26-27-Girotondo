import express, { type Express, type Request, type Response } from 'express'
import sectionsRouter from './routes/sections-router.js' 

const app: Express = express()
const port: number = 3000

app.use(express.json()) // legge i dati JSON inviati dal frontend

// rotta di prova
app.get('/api/health', (_req: Request, res: Response) => {
  res.json({ status: 'ok' })
})
app.use(sectionsRouter)

// 404: sempre dopo tutte le altre rotte
app.use((_req: Request, res: Response) => {
  res.status(404).json({ error: 'Not found' })
})

app.listen(port, () => {
  console.log(`Server is running on port ${port}`)
})