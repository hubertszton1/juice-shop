/*
 * Copyright (c) 2014-2026 Bjoern Kimminich & the OWASP Juice Shop contributors.
 * SPDX-License-Identifier: MIT
 */
import { type Request, type Response, type NextFunction } from 'express'
import * as models from '../models/index'

export function retrieveProductStock () {
  return (req: Request, res: Response, next: NextFunction) => {
    models.sequelize.query(`SELECT quantity FROM Quantities WHERE ProductId = ${req.params.id}`)
      .then(([quantities]: any) => {
        res.json({ status: 'success', data: quantities })
      }).catch((error: Error) => {
        next(error)
      })
  }
}
