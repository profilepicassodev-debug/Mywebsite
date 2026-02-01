"""
Receipt PDF Generator
Generates PDF receipts for payments using HTML to PDF conversion.
"""
import logging
from datetime import datetime
from typing import Optional
import io

logger = logging.getLogger(__name__)


def generate_receipt_pdf(
    payment_id: str,
    receipt_number: str,
    member_name: str,
    member_id: str,
    amount: float,
    payment_method: str,
    payment_type: str,
    payment_date: str,
    invoice_number: str,
    transaction_id: str
) -> Optional[bytes]:
    """
    Generate PDF receipt from HTML template.
    Returns PDF bytes or None if generation fails.
    """
    try:
        # Try using weasyprint first (best for HTML to PDF)
        try:
            from weasyprint import HTML
            from weasyprint.text.fonts import FontConfiguration
            
            logger.info(f"Generating PDF receipt for payment {payment_id} using WeasyPrint")
            
            html_content = generate_receipt_html(
                receipt_number=receipt_number,
                member_name=member_name,
                member_id=member_id,
                amount=amount,
                payment_method=payment_method,
                payment_type=payment_type,
                payment_date=payment_date,
                invoice_number=invoice_number,
                transaction_id=transaction_id
            )
            
            logger.debug(f"HTML content generated, length: {len(html_content)} characters")
            
            font_config = FontConfiguration()
            pdf_bytes = HTML(string=html_content).write_pdf(font_config=font_config)
            
            if pdf_bytes and isinstance(pdf_bytes, bytes) and len(pdf_bytes) > 0:
                logger.info(f"PDF generated successfully for payment {payment_id}, size: {len(pdf_bytes)} bytes")
                return pdf_bytes
            else:
                logger.error(f"PDF generation returned invalid result for payment {payment_id}: type={type(pdf_bytes)}, length={len(pdf_bytes) if pdf_bytes else 0}")
                return None
            
        except ImportError as import_err:
            logger.warning(f"WeasyPrint not installed: {str(import_err)}. Trying pdfkit...")
            # Fallback to pdfkit if weasyprint not available
            try:
                import pdfkit
                html_content = generate_receipt_html(
                    receipt_number=receipt_number,
                    member_name=member_name,
                    member_id=member_id,
                    amount=amount,
                    payment_method=payment_method,
                    payment_type=payment_type,
                    payment_date=payment_date,
                    invoice_number=invoice_number,
                    transaction_id=transaction_id
                )
                pdf_bytes = pdfkit.from_string(html_content, False)
                if pdf_bytes and isinstance(pdf_bytes, bytes) and len(pdf_bytes) > 0:
                    logger.info(f"PDF generated successfully using pdfkit for payment {payment_id}, size: {len(pdf_bytes)} bytes")
                    return pdf_bytes
                else:
                    logger.error(f"pdfkit returned invalid result for payment {payment_id}")
                    return None
            except ImportError:
                logger.error("pdfkit not installed. PDF generation unavailable.")
                return None
            except Exception as pdfkit_err:
                logger.error(f"pdfkit PDF generation failed for payment {payment_id}: {str(pdfkit_err)}", exc_info=True)
                return None
        except Exception as weasyprint_err:
            logger.error(f"WeasyPrint PDF generation failed for payment {payment_id}: {str(weasyprint_err)}", exc_info=True)
            # Try pdfkit as fallback
            try:
                import pdfkit
                logger.info(f"Attempting pdfkit fallback for payment {payment_id}")
                html_content = generate_receipt_html(
                    receipt_number=receipt_number,
                    member_name=member_name,
                    member_id=member_id,
                    amount=amount,
                    payment_method=payment_method,
                    payment_type=payment_type,
                    payment_date=payment_date,
                    invoice_number=invoice_number,
                    transaction_id=transaction_id
                )
                pdf_bytes = pdfkit.from_string(html_content, False)
                if pdf_bytes and isinstance(pdf_bytes, bytes) and len(pdf_bytes) > 0:
                    logger.info(f"PDF generated successfully using pdfkit fallback for payment {payment_id}, size: {len(pdf_bytes)} bytes")
                    return pdf_bytes
            except Exception as fallback_err:
                logger.error(f"pdfkit fallback also failed for payment {payment_id}: {str(fallback_err)}")
            return None
                
    except Exception as e:
        logger.error(f"Unexpected error generating PDF receipt for payment {payment_id}: {str(e)}", exc_info=True)
        return None


def generate_receipt_html(
    receipt_number: str,
    member_name: str,
    member_id: str,
    amount: float,
    payment_method: str,
    payment_type: str,
    payment_date: str,
    invoice_number: str,
    transaction_id: str
) -> str:
    """
    Generate HTML content for receipt.
    """
    # Format date
    try:
        if isinstance(payment_date, str):
            date_obj = datetime.fromisoformat(payment_date.replace('Z', '+00:00'))
        else:
            date_obj = payment_date
        formatted_date = date_obj.strftime('%d %b %Y')
    except:
        formatted_date = payment_date
    
    # Calculate GST (18% total: 9% SGST + 9% CGST)
    subtotal = amount / 1.18
    sgst = subtotal * 0.09
    cgst = subtotal * 0.09
    total = amount
    
    # Format payment method
    payment_method_display = payment_method.replace('_', ' ').title()
    
    html = f"""
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <title>Receipt {receipt_number}</title>
        <style>
            * {{ margin: 0; padding: 0; box-sizing: border-box; }}
            @page {{ 
                size: A4 landscape;
                margin: 0.5cm;
            }}
            body {{ 
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', sans-serif; 
                margin: 0; 
                padding: 20px; 
                background: #f0f9ff;
                font-size: 11px;
            }}
            .receipt-container {{
                width: 100%;
                max-width: 800px;
                margin: 0 auto;
                background: #ffffff;
                box-shadow: 0 15px 40px rgba(0,0,0,0.1);
                border: 1px solid rgba(135, 206, 235, 0.2);
            }}
            .header {{ 
                background: linear-gradient(135deg, #5AB9EA 0%, #87CEEB 50%, #5AB9EA 100%);
                color: #ffffff; 
                padding: 16px 25px; 
                display: flex;
                align-items: center;
                gap: 20px;
            }}
            .header h1 {{ 
                margin: 0; 
                font-size: 26px; 
                font-weight: 900;
                letter-spacing: 1.2px;
            }}
            .header-info {{
                flex: 1;
                font-size: 11px;
                line-height: 1.6;
            }}
            .body {{ 
                background: #ffffff; 
                padding: 20px 25px; 
            }}
            .receipt-title {{
                text-align: center;
                margin-bottom: 18px;
                padding-bottom: 10px;
                border-bottom: 3px solid #87CEEB;
            }}
            .receipt-title h2 {{ 
                color: #1e40af; 
                font-size: 26px; 
                font-weight: 900;
                margin: 0;
            }}
            .main-content {{
                display: grid;
                grid-template-columns: 2.2fr 1fr;
                gap: 25px;
                margin-bottom: 18px;
            }}
            .field {{ 
                margin-bottom: 12px; 
            }}
            .field label {{ 
                display: block; 
                font-weight: 800; 
                font-size: 9px; 
                color: #64748b; 
                margin-bottom: 5px;
                text-transform: uppercase;
            }}
            .field-value {{ 
                font-size: 13px; 
                font-weight: 700; 
                border-bottom: 2px solid #87CEEB;
                padding-bottom: 5px;
                color: #0f172a;
            }}
            .breakdown {{ 
                background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
                border-radius: 10px;
                padding: 14px;
                border: 2px solid #e2e8f0;
            }}
            .breakdown-title {{
                font-weight: 900;
                font-size: 12px;
                color: #1e40af;
                margin-bottom: 10px;
                text-align: center;
                padding-bottom: 8px;
                border-bottom: 2px solid #cbd5e1;
            }}
            .breakdown-item {{ 
                display: flex; 
                justify-content: space-between; 
                padding: 10px 12px; 
                background: #ffffff;
                border-radius: 6px; 
                margin-bottom: 7px;
                font-weight: 700;
                font-size: 12px;
            }}
            .breakdown-item.total {{
                background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
                color: #ffffff;
                font-size: 14px;
                font-weight: 900;
            }}
            .footer-note {{
                text-align: center;
                font-size: 9px;
                color: #64748b;
                margin: 12px 0;
                padding: 8px;
                background: #fef3c7;
                border-radius: 6px;
            }}
            .signature {{
                text-align: right;
                margin-top: 20px;
            }}
            .signature-line {{
                border-top: 2px solid #1e40af;
                width: 200px;
                margin-left: auto;
                margin-bottom: 6px;
                padding-top: 6px;
            }}
        </style>
    </head>
    <body>
        <div class="receipt-container">
            <div class="header">
                <div>
                    <h1>the XL gym</h1>
                    <p style="margin: 4px 0 0 0; font-size: 12px; font-style: italic;">Fitness is life by the gym</p>
                </div>
                <div class="header-info">
                    <p><strong>Address:</strong> Kisan Chowk, Market Yard, South Shivaji Nagar 2, Sangli 416 416</p>
                    <p><strong>Phone:</strong> 8686152777, 8686162777</p>
                    <p><strong>Email:</strong> thexlgym@gmail.com</p>
                    <p><strong>GSTIN:</strong> 27AAMFT8335K1ZI</p>
                </div>
            </div>
            <div class="body">
                <div class="receipt-title">
                    <h2>RECEIPT</h2>
                    <div style="color: #5AB9EA; font-size: 11px; font-weight: 700; margin-top: 6px;">
                        Receipt No: {receipt_number} | Member ID: {member_id}
                    </div>
                </div>
                <div class="main-content">
                    <div>
                        <div class="field">
                            <label>Receipt No.:</label>
                            <div class="field-value">{receipt_number}</div>
                        </div>
                        <div class="field">
                            <label>Date:</label>
                            <div class="field-value">{formatted_date}</div>
                        </div>
                        <div class="field">
                            <label>Received with Thanks from:</label>
                            <div class="field-value">{member_name}</div>
                        </div>
                        <div class="field">
                            <label>A sum of Rupees:</label>
                            <div class="field-value">₹{amount:,.2f} /-</div>
                        </div>
                        <div class="field">
                            <label>Payment Mode:</label>
                            <div class="field-value">{payment_method_display}</div>
                        </div>
                        <div class="field">
                            <label>Program / Facility:</label>
                            <div class="field-value">{payment_type}</div>
                        </div>
                    </div>
                    <div>
                        <div class="breakdown">
                            <div class="breakdown-title">Payment Breakdown</div>
                            <div class="breakdown-item">
                                <span>Subtotal:</span>
                                <span>₹{subtotal:,.2f}</span>
                            </div>
                            <div class="breakdown-item">
                                <span>SGST 9%:</span>
                                <span>₹{sgst:,.2f}</span>
                            </div>
                            <div class="breakdown-item">
                                <span>CGST 9%:</span>
                                <span>₹{cgst:,.2f}</span>
                            </div>
                            <div class="breakdown-item total">
                                <span>TOTAL:</span>
                                <span>₹{total:,.2f}</span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="footer-note">
                    (Subject to Realisation of Cheque)
                </div>
                <div class="signature">
                    <div class="signature-line"></div>
                    <p style="font-weight: 800; color: #1e40af; margin: 0; font-size: 11px;">Authorized Signature</p>
                    <p style="font-size: 9px; color: #64748b; margin-top: 4px;">the XL gym</p>
                </div>
            </div>
        </div>
    </body>
    </html>
    """
    return html
