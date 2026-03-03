import { Injectable } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(private readonly prisma: PrismaService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: process.env.JWT_TOKEN,
    });
  }

async validate(payload: any) {
  // ✅ support both token shapes: {userId: 2} or {sub: 2}
  const id = payload?.userId ?? payload?.sub;

  if (!id) {
    // no id in token => invalid auth
    return null;
  }

  try {
    // Charger l'utilisateur avec l'organisation
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id },
      include: { organization: true },
    });

    if (!user) {
      // ✅ minimal user object, but MUST include id
      return { id, userId: id, organization: null };
    }

    // Fallback manuel si l'organisation n'est pas trouvée
    let org = user.organization;
    if (!org && user.organizationId) {
      try {
        org = await this.prisma.prismaClient.organization.findUnique({
          where: { id: user.organizationId },
        });
      } catch (_) {
        org = null;
      }
    }

    // ✅ return normalized shape (id + userId present)
    return {
      ...user,
      id: user.id,
      userId: user.id,
      organization: org ?? null,
    };
  } catch (err) {
    // ✅ never return id: undefined
    return { id, userId: id, organization: null };
  }
}
}
