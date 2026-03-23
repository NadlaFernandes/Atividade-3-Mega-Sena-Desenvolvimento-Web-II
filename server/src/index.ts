import express, { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import cors from 'cors';

const app = express();
const prisma = new PrismaClient();

app.use(cors());
app.use(express.json());

// Rota: Concurso mais recente
app.get('/', async (req: Request, res: Response) => {
  const latest = await prisma.megasena.findFirst({
    orderBy: { concurso: 'desc' }
  });
  res.json(latest);
});

// Rota: Concurso específico
app.get('/:numero', async (req: Request, res: Response) => {
  const { numero } = req.params;
  const concursoNum = Number.parseInt(numero, 10);

  if (!Number.isFinite(concursoNum)) {
    return res.status(400).json({ message: 'Número de concurso inválido' });
  }

  try {
    const concurso = await prisma.megasena.findUnique({
      where: { concurso: concursoNum }
    });

    if (!concurso) {
      return res.status(404).json({ message: `Não existem dados do concurso ${concursoNum}` });
    }

    return res.json(concurso);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Erro interno no servidor' });
  }
});

app.listen(3001, () => console.log("Servidor rodando na porta 3001"));