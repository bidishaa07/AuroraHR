import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

export function middleware(request: NextRequest) {
  const session = request.cookies.get("aurora_access");
  const isAuthPage = request.nextUrl.pathname === "/login" || request.nextUrl.pathname === "/register";
  // Render terminates TLS at its edge and proxies the request to the internal
  // Next.js process. Build redirects from the forwarded public origin so the
  // browser is never sent to the container's localhost URL.
  const forwardedProto = request.headers.get("x-forwarded-proto")?.split(",")[0].trim();
  const forwardedHost = request.headers.get("x-forwarded-host")?.split(",")[0].trim();
  const publicOrigin = forwardedProto && forwardedHost ? `${forwardedProto}://${forwardedHost}` : request.url;
  if (!session && !isAuthPage) return NextResponse.redirect(new URL("/login", publicOrigin));
  if (session && isAuthPage) return NextResponse.redirect(new URL("/", publicOrigin));
  return NextResponse.next();
}

export const config = { matcher: ["/", "/login", "/register"] };

