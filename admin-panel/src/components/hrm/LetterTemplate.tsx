"use client"

import { useRef } from "react"
import { Printer, Download, X } from "lucide-react"
import { format } from "date-fns"

interface LetterTemplateProps {
  type: "appointment" | "termination" | "offer" | "warning"
  data: any
  onClose: () => void
  companyName?: string
  companyAddress?: string
  locationName?: string
}

export function LetterTemplate({ type, data, onClose, companyName = "TheXL Gym", companyAddress = "Sangli & Kolhapur", locationName }: LetterTemplateProps) {
  const letterRef = useRef<HTMLDivElement>(null)

  const handlePrint = () => {
    if (letterRef.current) {
      const printWindow = window.open("", "_blank")
      if (printWindow) {
        printWindow.document.write(`
          <!DOCTYPE html>
          <html>
            <head>
              <title>${type.charAt(0).toUpperCase() + type.slice(1)} Letter</title>
              <style>
                @media print {
                  body { margin: 0; padding: 20px; }
                  .no-print { display: none; }
                }
                body {
                  font-family: 'Times New Roman', serif;
                  line-height: 1.6;
                  color: #000;
                  max-width: 800px;
                  margin: 0 auto;
                  padding: 40px;
                }
                .letter-header {
                  text-align: center;
                  margin-bottom: 40px;
                  border-bottom: 2px solid #000;
                  padding-bottom: 20px;
                }
                .letter-header h1 {
                  font-size: 24px;
                  font-weight: bold;
                  margin: 0 0 10px 0;
                  color: #000;
                }
                .letter-header p {
                  margin: 5px 0;
                  color: #333;
                }
                .letter-date {
                  text-align: right;
                  margin-bottom: 30px;
                  color: #000;
                }
                .letter-body {
                  margin-bottom: 30px;
                  color: #000;
                }
                .letter-body p {
                  margin-bottom: 15px;
                  text-align: justify;
                  color: #000;
                }
                .letter-signature {
                  margin-top: 60px;
                }
                .signature-line {
                  border-top: 1px solid #000;
                  width: 200px;
                  margin-top: 50px;
                }
              </style>
            </head>
            <body>
              ${letterRef.current.innerHTML}
            </body>
          </html>
        `)
        printWindow.document.close()
        printWindow.focus()
        setTimeout(() => {
          printWindow.print()
        }, 250)
      }
    }
  }

  const handleDownload = () => {
    if (letterRef.current) {
      const printWindow = window.open("", "_blank")
      if (printWindow) {
        printWindow.document.write(`
          <!DOCTYPE html>
          <html>
            <head>
              <title>${type.charAt(0).toUpperCase() + type.slice(1)} Letter - ${data.employee_name || data.candidate_name}</title>
              <style>
                body {
                  font-family: 'Times New Roman', serif;
                  line-height: 1.6;
                  color: #000;
                  max-width: 800px;
                  margin: 0 auto;
                  padding: 40px;
                }
                .letter-header {
                  text-align: center;
                  margin-bottom: 40px;
                  border-bottom: 2px solid #000;
                  padding-bottom: 20px;
                }
                .letter-header h1 {
                  font-size: 24px;
                  font-weight: bold;
                  margin: 0 0 10px 0;
                  color: #000;
                }
                .letter-header p {
                  margin: 5px 0;
                  color: #333;
                }
                .letter-date {
                  text-align: right;
                  margin-bottom: 30px;
                  color: #000;
                }
                .letter-body {
                  margin-bottom: 30px;
                  color: #000;
                }
                .letter-body p {
                  margin-bottom: 15px;
                  text-align: justify;
                  color: #000;
                }
                .letter-signature {
                  margin-top: 60px;
                }
                .signature-line {
                  border-top: 1px solid #000;
                  width: 200px;
                  margin-top: 50px;
                }
              </style>
            </head>
            <body>
              ${letterRef.current.innerHTML}
            </body>
          </html>
        `)
        printWindow.document.close()
        
        // Trigger download
        const link = document.createElement("a")
        link.href = "data:text/html;charset=utf-8," + encodeURIComponent(printWindow.document.documentElement.outerHTML)
        link.download = `${type}_letter_${data.employee_name || data.candidate_name}_${format(new Date(), "yyyy-MM-dd")}.html`
        link.click()
      }
    }
  }

  const renderLetterContent = () => {
    const today = format(new Date(), "MMMM dd, yyyy")
    
    switch (type) {
      case "appointment":
        return (
          <div ref={letterRef} className="bg-white p-12 rounded-lg shadow-lg max-w-4xl mx-auto" style={{ color: '#000' }}>
            <div className="letter-header">
              <h1 style={{ color: '#000' }}>{companyName}</h1>
              <p style={{ color: '#333' }}>{companyAddress}</p>
            </div>
            
            <div className="letter-date" style={{ color: '#000' }}>
              Date: {data.appointment_date ? format(new Date(data.appointment_date), "MMMM dd, yyyy") : today}
            </div>
            
            <div className="letter-body" style={{ color: '#000' }}>
              <p style={{ fontWeight: 'bold', color: '#000' }}>To,</p>
              <p style={{ color: '#000' }}>{data.employee_name}</p>
              <p style={{ color: '#000' }}>Employee ID: {data.employee_id}</p>
              {data.department && <p style={{ color: '#000' }}>Department: {data.department}</p>}
              {locationName && <p style={{ color: '#000' }}>Location: {locationName}</p>}
              <br />
              
              <p style={{ fontWeight: 'bold', color: '#000' }}>Subject: Appointment Letter</p>
              <br />
              
              <p style={{ color: '#000' }}>
                Dear {data.employee_name},
              </p>
              
              <p style={{ color: '#000' }}>
                We are pleased to inform you that you have been appointed as <strong>{data.position}</strong> in the <strong>{data.department}</strong> department of {companyName}, effective from <strong>{data.appointment_date ? format(new Date(data.appointment_date), "MMMM dd, yyyy") : "the date mentioned above"}</strong>.
              </p>
              
              {data.reporting_to && (
                <p style={{ color: '#000' }}>
                  You will be reporting to <strong>{data.reporting_to}</strong>.
                </p>
              )}
              
              {data.terms && (
                <>
                  <p style={{ color: '#000' }}>
                    <strong>Terms and Conditions:</strong>
                  </p>
                  <div style={{ marginLeft: '20px', color: '#000' }}>
                    {data.terms.split('\n').map((term: string, idx: number) => (
                      <p key={idx} style={{ color: '#000' }}>{term}</p>
                    ))}
                  </div>
                </>
              )}
              
              <p style={{ color: '#000' }}>
                We welcome you to our team and look forward to a successful association. Please confirm your acceptance of this appointment by signing and returning a copy of this letter.
              </p>
              
              <p style={{ color: '#000' }}>
                Best regards,
              </p>
            </div>
            
            <div className="letter-signature">
              <div className="signature-line"></div>
              <p style={{ marginTop: '10px', color: '#000' }}>Authorized Signatory</p>
              <p style={{ color: '#000' }}>{companyName}</p>
            </div>
          </div>
        )
        
      case "termination":
        return (
          <div ref={letterRef} className="bg-white p-12 rounded-lg shadow-lg max-w-4xl mx-auto" style={{ color: '#000' }}>
            <div className="letter-header">
              <h1 style={{ color: '#000' }}>{companyName}</h1>
              <p style={{ color: '#333' }}>{companyAddress}</p>
            </div>
            
            <div className="letter-date" style={{ color: '#000' }}>
              Date: {data.termination_date ? format(new Date(data.termination_date), "MMMM dd, yyyy") : today}
            </div>
            
            <div className="letter-body" style={{ color: '#000' }}>
              <p style={{ fontWeight: 'bold', color: '#000' }}>To,</p>
              <p style={{ color: '#000' }}>{data.employee_name}</p>
              <p style={{ color: '#000' }}>Employee ID: {data.employee_id}</p>
              {locationName && <p style={{ color: '#000' }}>Location: {locationName}</p>}
              <br />
              
              <p style={{ fontWeight: 'bold', color: '#000' }}>Subject: Termination of Employment</p>
              <br />
              
              <p style={{ color: '#000' }}>
                Dear {data.employee_name},
              </p>
              
              <p style={{ color: '#000' }}>
                This letter serves as formal notice of termination of your employment with {companyName}, effective <strong>{data.last_working_day ? format(new Date(data.last_working_day), "MMMM dd, yyyy") : "as mentioned below"}</strong>.
              </p>
              
              {data.reason && (
                <p style={{ color: '#000' }}>
                  <strong>Reason for Termination:</strong> {data.reason}
                </p>
              )}
              
              {data.notice_period && (
                <p style={{ color: '#000' }}>
                  As per your employment contract, you are required to serve a notice period of <strong>{data.notice_period} days</strong>. Your last working day will be <strong>{data.last_working_day ? format(new Date(data.last_working_day), "MMMM dd, yyyy") : "as per company policy"}</strong>.
                </p>
              )}
              
              <p style={{ color: '#000' }}>
                Please ensure that all company property, access cards, and any other items issued to you are returned before your last working day. You will receive your final settlement as per company policy.
              </p>
              
              <p style={{ color: '#000' }}>
                We thank you for your service and wish you the best in your future endeavors.
              </p>
              
              <p style={{ color: '#000' }}>
                Sincerely,
              </p>
            </div>
            
            <div className="letter-signature">
              <div className="signature-line"></div>
              <p style={{ marginTop: '10px', color: '#000' }}>{data.issued_by || "HR Manager"}</p>
              <p style={{ color: '#000' }}>{companyName}</p>
            </div>
          </div>
        )
        
      case "offer":
        return (
          <div ref={letterRef} className="bg-white p-12 rounded-lg shadow-lg max-w-4xl mx-auto" style={{ color: '#000' }}>
            <div className="letter-header">
              <h1 style={{ color: '#000' }}>{companyName}</h1>
              <p style={{ color: '#333' }}>{companyAddress}</p>
            </div>
            
            <div className="letter-date" style={{ color: '#000' }}>
              Date: {today}
            </div>
            
            <div className="letter-body" style={{ color: '#000' }}>
              <p style={{ fontWeight: 'bold', color: '#000' }}>To,</p>
              <p style={{ color: '#000' }}>{data.candidate_name}</p>
              {locationName && <p style={{ color: '#000' }}>Location: {locationName}</p>}
              <br />
              
              <p style={{ fontWeight: 'bold', color: '#000' }}>Subject: Job Offer Letter</p>
              <br />
              
              <p style={{ color: '#000' }}>
                Dear {data.candidate_name},
              </p>
              
              <p style={{ color: '#000' }}>
                We are pleased to offer you the position of <strong>{data.position}</strong> in the <strong>{data.department}</strong> department at {companyName}.
              </p>
              
              <p style={{ color: '#000' }}>
                <strong>Position:</strong> {data.position}<br />
                <strong>Department:</strong> {data.department}<br />
                <strong>Start Date:</strong> {data.start_date ? format(new Date(data.start_date), "MMMM dd, yyyy") : "To be discussed"}<br />
                <strong>Salary:</strong> ₹{parseFloat(data.salary || 0).toLocaleString('en-IN')} per month
              </p>
              
              {data.offer_valid_until && (
                <p style={{ color: '#000' }}>
                  This offer is valid until <strong>{format(new Date(data.offer_valid_until), "MMMM dd, yyyy")}</strong>. Please confirm your acceptance by this date.
                </p>
              )}
              
              {data.terms && (
                <>
                  <p style={{ color: '#000' }}>
                    <strong>Terms and Conditions:</strong>
                  </p>
                  <div style={{ marginLeft: '20px', color: '#000' }}>
                    {data.terms.split('\n').map((term: string, idx: number) => (
                      <p key={idx} style={{ color: '#000' }}>{term}</p>
                    ))}
                  </div>
                </>
              )}
              
              <p style={{ color: '#000' }}>
                We are excited about the possibility of you joining our team and contributing to our success. Please confirm your acceptance of this offer by signing and returning a copy of this letter.
              </p>
              
              <p style={{ color: '#000' }}>
                We look forward to welcoming you to {companyName}.
              </p>
              
              <p style={{ color: '#000' }}>
                Best regards,
              </p>
            </div>
            
            <div className="letter-signature">
              <div className="signature-line"></div>
              <p style={{ marginTop: '10px', color: '#000' }}>HR Manager</p>
              <p style={{ color: '#000' }}>{companyName}</p>
            </div>
          </div>
        )
        
      case "warning":
        return (
          <div ref={letterRef} className="bg-white p-12 rounded-lg shadow-lg max-w-4xl mx-auto" style={{ color: '#000' }}>
            <div className="letter-header">
              <h1 style={{ color: '#000' }}>{companyName}</h1>
              <p style={{ color: '#333' }}>{companyAddress}</p>
            </div>
            
            <div className="letter-date" style={{ color: '#000' }}>
              Date: {data.warning_date ? format(new Date(data.warning_date), "MMMM dd, yyyy") : today}
            </div>
            
            <div className="letter-body" style={{ color: '#000' }}>
              <p style={{ fontWeight: 'bold', color: '#000' }}>To,</p>
              <p style={{ color: '#000' }}>{data.employee_name}</p>
              <p style={{ color: '#000' }}>Employee ID: {data.employee_id}</p>
              {locationName && <p style={{ color: '#000' }}>Location: {locationName}</p>}
              <br />
              
              <p style={{ fontWeight: 'bold', color: '#000' }}>Subject: {data.warning_type === "final" ? "Final Warning" : data.warning_type === "written" ? "Written Warning" : "Verbal Warning"} Notice</p>
              <br />
              
              <p style={{ color: '#000' }}>
                Dear {data.employee_name},
              </p>
              
              <p style={{ color: '#000' }}>
                This letter serves as a <strong>{data.warning_type === "final" ? "FINAL WARNING" : data.warning_type === "written" ? "WRITTEN WARNING" : "VERBAL WARNING"}</strong> regarding your conduct and performance at {companyName}.
              </p>
              
              <p style={{ color: '#000' }}>
                <strong>Issue Description:</strong>
              </p>
              <p style={{ color: '#000', marginLeft: '20px' }}>
                {data.issue_description}
              </p>
              
              {data.action_required && (
                <>
                  <p style={{ color: '#000' }}>
                    <strong>Action Required:</strong>
                  </p>
                  <p style={{ color: '#000', marginLeft: '20px' }}>
                    {data.action_required}
                  </p>
                </>
              )}
              
              {data.warning_type === "final" && (
                <p style={{ color: '#000', fontWeight: 'bold' }}>
                  Please note that this is your final warning. Any further violations may result in immediate termination of your employment.
                </p>
              )}
              
              <p style={{ color: '#000' }}>
                We expect immediate improvement in your conduct and performance. This warning will be kept in your employment record.
              </p>
              
              <p style={{ color: '#000' }}>
                Sincerely,
              </p>
            </div>
            
            <div className="letter-signature">
              <div className="signature-line"></div>
              <p style={{ marginTop: '10px', color: '#000' }}>{data.issued_by || "HR Manager"}</p>
              <p style={{ color: '#000' }}>{companyName}</p>
            </div>
          </div>
        )
        
      default:
        return null
    }
  }

  return (
    <div className="fixed inset-0 z-50 overflow-y-auto">
      <div className="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
        <div className="fixed inset-0 transition-opacity bg-gray-900/60 backdrop-blur-sm" onClick={onClose}></div>
        
        <div className="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-6xl sm:w-full">
          <div className="bg-white px-6 pt-6 pb-4 sm:p-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-2xl font-black text-gray-900">
                {type.charAt(0).toUpperCase() + type.slice(1)} Letter Preview
              </h3>
              <div className="flex items-center gap-2">
                <button
                  onClick={handlePrint}
                  className="inline-flex items-center px-4 py-2 border-2 border-gray-800 rounded-xl text-sm font-bold text-gray-900 bg-white hover:bg-gray-50 transition-all"
                >
                  <Printer className="h-4 w-4 mr-2" />
                  Print
                </button>
                <button
                  onClick={handleDownload}
                  className="inline-flex items-center px-4 py-2 border-2 border-gray-800 rounded-xl text-sm font-bold text-gray-900 bg-white hover:bg-gray-50 transition-all"
                >
                  <Download className="h-4 w-4 mr-2" />
                  Download
                </button>
                <button
                  onClick={onClose}
                  className="inline-flex items-center px-4 py-2 border-2 border-gray-800 rounded-xl text-sm font-bold text-gray-900 bg-white hover:bg-gray-50 transition-all"
                >
                  <X className="h-4 w-4" />
                </button>
              </div>
            </div>
            
            <div className="mt-4 overflow-y-auto max-h-[calc(100vh-200px)]">
              {renderLetterContent()}
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

