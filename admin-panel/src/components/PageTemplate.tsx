import { ReactNode } from "react"

interface PageTemplateProps {
  title: string
  children: ReactNode
  actions?: ReactNode
}

export function PageTemplate({ title, actions, children }: PageTemplateProps) {
  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <h1 className="text-3xl font-bold">{title}</h1>
          {actions && <div>{actions}</div>}
        </div>
        {children}
      </div>
    </div>
  )
}

export function Card({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <div className={`bg-white dark:bg-gray-800 rounded-lg shadow p-6 ${className}`}>
      {children}
    </div>
  )
}

export function StatCard({ title, value, icon, color = "blue" }: any) {
  const colors = {
    blue: "bg-blue-500",
    green: "bg-green-500",
    red: "bg-red-500",
    orange: "bg-orange-500",
    purple: "bg-purple-500",
    yellow: "bg-yellow-500"
  }

  return (
    <Card>
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 dark:text-gray-400">{title}</p>
          <p className="text-2xl font-bold mt-2">{value}</p>
        </div>
        <div className={`${colors[color as keyof typeof colors]} text-white p-3 rounded-lg`}>
          {icon}
        </div>
      </div>
    </Card>
  )
}

export function DataTable({ columns, data, onEdit, onDelete }: any) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full">
        <thead>
          <tr className="border-b">
            {columns.map((col: any) => (
              <th key={col.key} className="text-left py-3 px-4">{col.label}</th>
            ))}
            {(onEdit || onDelete) && <th className="text-left py-3 px-4">Actions</th>}
          </tr>
        </thead>
        <tbody>
          {data.map((row: any, index: number) => (
            <tr key={index} className="border-b hover:bg-gray-50 dark:hover:bg-gray-700">
              {columns.map((col: any) => (
                <td key={col.key} className="py-3 px-4">{row[col.key]}</td>
              ))}
              {(onEdit || onDelete) && (
                <td className="py-3 px-4">
                  <div className="flex gap-2">
                    {onEdit && (
                      <button onClick={() => onEdit(row)} className="text-blue-600 hover:underline">
                        Edit
                      </button>
                    )}
                    {onDelete && (
                      <button onClick={() => onDelete(row)} className="text-red-600 hover:underline">
                        Delete
                      </button>
                    )}
                  </div>
                </td>
              )}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
