-- CreateEnum
CREATE TYPE "EstadoFrase" AS ENUM ('PENDENTE', 'APROVADA', 'REJEITADA');

-- CreateEnum
CREATE TYPE "EstadoTurno" AS ENUM ('EM_SERVICO', 'EM_PAUSA', 'FECHADO');

-- CreateEnum
CREATE TYPE "ValidacaoTurno" AS ENUM ('PENDENTE', 'VALIDADO', 'INVALIDADO');

-- CreateEnum
CREATE TYPE "TipoTicket" AS ENUM ('GERAL', 'INTERNO');

-- CreateEnum
CREATE TYPE "EstadoTicket" AS ENUM ('ABERTO', 'ASSUMIDO', 'FECHADO');

-- CreateEnum
CREATE TYPE "TipoModeracao" AS ENUM ('WARN', 'TIMEOUT', 'UNTIMEOUT', 'KICK', 'BAN', 'UNBAN');

-- CreateEnum
CREATE TYPE "TipoPunicao" AS ENUM ('ADVERTENCIA_VERBAL', 'ADVERTENCIA_ESCRITA', 'SUSPENSAO', 'DESPROMOCAO', 'EXPULSAO');

-- AlterTable
ALTER TABLE "FrasePresence" ADD COLUMN     "aprovadoEm" TIMESTAMP(3),
ADD COLUMN     "aprovadoPor" TEXT,
ADD COLUMN     "estado" "EstadoFrase" NOT NULL DEFAULT 'APROVADA';

-- CreateTable
CREATE TABLE "RegistoPonto" (
    "id" SERIAL NOT NULL,
    "servidorId" TEXT NOT NULL,
    "utilizadorId" TEXT NOT NULL,
    "estado" "EstadoTurno" NOT NULL DEFAULT 'EM_SERVICO',
    "entradaEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "saidaEm" TIMESTAMP(3),
    "pausaIniciadaEm" TIMESTAMP(3),
    "totalMinutosPausa" INTEGER NOT NULL DEFAULT 0,
    "totalMinutos" INTEGER NOT NULL DEFAULT 0,
    "validacao" "ValidacaoTurno" NOT NULL DEFAULT 'PENDENTE',
    "validadoPor" TEXT,
    "validadoEm" TIMESTAMP(3),
    "motivoInvalido" TEXT,

    CONSTRAINT "RegistoPonto_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Ticket" (
    "id" SERIAL NOT NULL,
    "servidorId" TEXT NOT NULL,
    "canalId" TEXT NOT NULL,
    "autorId" TEXT NOT NULL,
    "tipo" "TipoTicket" NOT NULL,
    "motivo" TEXT NOT NULL,
    "dados" JSONB NOT NULL DEFAULT '{}',
    "estado" "EstadoTicket" NOT NULL DEFAULT 'ABERTO',
    "atendidoPorId" TEXT,
    "fechadoPorId" TEXT,
    "fechadoEm" TIMESTAMP(3),
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Ticket_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RegistoModeracao" (
    "id" SERIAL NOT NULL,
    "servidorId" TEXT NOT NULL,
    "utilizadorId" TEXT NOT NULL,
    "moderadorId" TEXT NOT NULL,
    "tipo" "TipoModeracao" NOT NULL,
    "motivo" TEXT NOT NULL,
    "duracaoMin" INTEGER,
    "ativo" BOOLEAN NOT NULL DEFAULT true,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "RegistoModeracao_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProcessoDisciplinar" (
    "id" SERIAL NOT NULL,
    "servidorId" TEXT NOT NULL,
    "agenteId" TEXT NOT NULL,
    "superiorId" TEXT NOT NULL,
    "tipo" "TipoPunicao" NOT NULL,
    "motivo" TEXT NOT NULL,
    "artigo" TEXT,
    "diasSuspensao" INTEGER,
    "ativo" BOOLEAN NOT NULL DEFAULT true,
    "revogadoEm" TIMESTAMP(3),
    "revogadoPor" TEXT,
    "motivoRevogacao" TEXT,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ProcessoDisciplinar_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "RegistoPonto_servidorId_utilizadorId_idx" ON "RegistoPonto"("servidorId", "utilizadorId");

-- CreateIndex
CREATE INDEX "RegistoPonto_servidorId_estado_idx" ON "RegistoPonto"("servidorId", "estado");

-- CreateIndex
CREATE UNIQUE INDEX "Ticket_canalId_key" ON "Ticket"("canalId");

-- CreateIndex
CREATE INDEX "Ticket_servidorId_estado_idx" ON "Ticket"("servidorId", "estado");

-- CreateIndex
CREATE INDEX "RegistoModeracao_servidorId_utilizadorId_idx" ON "RegistoModeracao"("servidorId", "utilizadorId");

-- CreateIndex
CREATE INDEX "ProcessoDisciplinar_servidorId_agenteId_idx" ON "ProcessoDisciplinar"("servidorId", "agenteId");

-- CreateIndex
CREATE INDEX "FrasePresence_estado_idx" ON "FrasePresence"("estado");

-- AddForeignKey
ALTER TABLE "RegistoPonto" ADD CONSTRAINT "RegistoPonto_servidorId_fkey" FOREIGN KEY ("servidorId") REFERENCES "Servidor"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Ticket" ADD CONSTRAINT "Ticket_servidorId_fkey" FOREIGN KEY ("servidorId") REFERENCES "Servidor"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RegistoModeracao" ADD CONSTRAINT "RegistoModeracao_servidorId_fkey" FOREIGN KEY ("servidorId") REFERENCES "Servidor"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProcessoDisciplinar" ADD CONSTRAINT "ProcessoDisciplinar_servidorId_fkey" FOREIGN KEY ("servidorId") REFERENCES "Servidor"("id") ON DELETE CASCADE ON UPDATE CASCADE;
