import { NextResponse } from 'next/server';

export async function GET(request: Request, context: { params: { id: string } }) {
  return NextResponse.json({ message: 'Staff member endpoint - Coming soon' });
}

export async function PATCH(request: Request, context: { params: { id: string } }) {
  return NextResponse.json({ message: 'Update staff endpoint - Coming soon' });
}

export async function DELETE(request: Request, context: { params: { id: string } }) {
  return new Response(null, { status: 204 });
}