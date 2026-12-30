import { createConnection, type Connection } from 'mysql2/promise'

export const connection: Connection = await createConnection({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'girotondo',
  dateStrings: ['DATE'],
})