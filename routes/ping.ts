/*
 * Copyright (c) 2014-2026 Bjoern Kimminich & the OWASP Juice Shop contributors.
 * SPDX-License-Identifier: MIT
 */
import { type Request, type Response, type NextFunction } from 'express'
import * as childProcess from 'child_process'

export function pingHost () {
  return (req: Request, res: Response, next: NextFunction) => {
    const host = req.query.host as string
    childProcess.exec(`ping -c 1 ${host}`, (error, stdout) => {
      if (error != null) {
        next(error)
        return
      }
      res.json({ status: 'success', output: stdout })
    })
  }
}
