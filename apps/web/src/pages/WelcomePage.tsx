import { CheckCircle2, Database, MonitorSmartphone, Server } from 'lucide-react'

const services = [
  { label: 'API Laravel', icon: Server, value: 'http://localhost:8080' },
  { label: 'React + Vite', icon: MonitorSmartphone, value: 'http://localhost:5173' },
  { label: 'MariaDB', icon: Database, value: 'localhost:3307' },
]

export function WelcomePage() {
  return (
    <main className="min-h-screen px-5 py-10 sm:px-8">
      <section className="mx-auto max-w-5xl overflow-hidden rounded-[28px] border border-slate-200 bg-white shadow-xl shadow-slate-200/60">
        <div className="border-b border-slate-100 px-6 py-8 sm:px-10">
          <span className="inline-flex items-center gap-2 rounded-full bg-emerald-50 px-3 py-1 text-sm font-semibold text-emerald-700">
            <CheckCircle2 size={16} /> Proyecto inicializado
          </span>
          <h1 className="mt-5 text-3xl font-black tracking-tight text-slate-900 sm:text-5xl">
            Tienda Universal V2
          </h1>
          <p className="mt-4 max-w-2xl text-base leading-7 text-slate-600 sm:text-lg">
            Base multiplataforma preparada para construir el POS, inventario, caja,
            sucursales y sincronizaciÃ³n sin conexiÃ³n.
          </p>
        </div>

        <div className="grid gap-4 p-6 sm:grid-cols-3 sm:p-10">
          {services.map(({ label, icon: Icon, value }) => (
            <article key={label} className="rounded-2xl border border-slate-200 bg-slate-50 p-5">
              <Icon className="text-slate-700" size={24} />
              <h2 className="mt-4 font-bold text-slate-900">{label}</h2>
              <p className="mt-1 break-all text-sm text-slate-500">{value}</p>
            </article>
          ))}
        </div>
      </section>
    </main>
  )
}
