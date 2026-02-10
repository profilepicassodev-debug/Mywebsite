"""
Professional HTML Email Templates for TheXL Gym
Includes logo, brand colors, and beautiful responsive design
"""
import os
from typing import Optional

# Contact email for support and queries
CONTACT_EMAIL = "thexlgymsangli@gmail.com"

# Logo removed from email templates


def _get_membership_details_html(
    membership_id: Optional[str],
    membership_type: Optional[str],
    start_date: Optional[str]
) -> str:
    """Helper function to build membership details HTML with elegant table styling"""
    if not (membership_id or membership_type or start_date):
        return ""
    
    # Format start date if provided
    formatted_start_date = start_date
    if start_date:
        try:
            from datetime import datetime
            if isinstance(start_date, str):
                date_obj = datetime.fromisoformat(start_date.replace('Z', '+00:00'))
                formatted_start_date = date_obj.strftime('%d %B %Y')
        except:
            pass
    
    rows = []
    if membership_id:
        rows.append(f"""<tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Membership ID:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                        {membership_id}
                    </td>
                </tr>""")
    if membership_type:
        rows.append(f"""<tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Membership Type:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                        {membership_type}
                    </td>
                </tr>""")
    if formatted_start_date:
        rows.append(f"""<tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Start Date:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                        {formatted_start_date}
                    </td>
                </tr>""")
    
    return f"""
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.08) 0%, rgba(91, 168, 211, 0.08) 100%); border-radius: 10px; padding: 25px; margin: 25px 0; border: 2px solid rgba(135, 206, 235, 0.2);">
            <h3 style="margin: 0 0 20px 0; font-size: 19px; font-weight: 700; color: #5BA8D3; text-align: center; letter-spacing: 0.5px;">
                Your Membership Details
            </h3>
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="border-collapse: collapse;">
                {''.join(rows)}
            </table>
        </div>
        """

def get_email_base_template(
    title: str,
    greeting: str,
    main_content: str,
    footer_text: Optional[str] = None,
    cta_text: Optional[str] = None,
    cta_link: Optional[str] = None
) -> str:
    """
    Generate a professional HTML email template with logo and brand styling
    
    Args:
        title: Main title/heading
        greeting: Personalized greeting (e.g., "Dear John,")
        main_content: Main email content (HTML)
        footer_text: Optional footer text
        cta_text: Optional call-to-action button text
        cta_link: Optional call-to-action button link
    """
    
    # Build CTA button HTML if provided
    cta_html = ""
    if cta_text and cta_link:
        cta_html = f"""
                                <tr>
                                    <td align="center" style="padding-bottom: 30px;">
                                        <table role="presentation" cellspacing="0" cellpadding="0" border="0">
                                            <tr>
                                                <td align="center" style="background: linear-gradient(135deg, #87CEEB 0%, #5BA8D3 100%); border-radius: 8px; box-shadow: 0 4px 12px rgba(135, 206, 235, 0.3);">
                                                    <a href="{cta_link}" style="display: inline-block; padding: 16px 32px; font-size: 16px; font-weight: 600; color: #ffffff; text-decoration: none; border-radius: 8px;">
                                                        {cta_text}
                                                    </a>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>"""
    
    # Build footer text HTML if provided
    footer_html = ""
    if footer_text:
        footer_html = f"""
                                <tr>
                                    <td style="padding-top: 20px;">
                                        <p style="margin: 0; font-size: 14px; color: #718096; line-height: 1.6; text-align: center;">
                                            {footer_text}
                                        </p>
                                    </td>
                                </tr>"""
    
    # Get current year for copyright
    from datetime import datetime
    current_year = datetime.now().year
    
    html = f"""
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <title>{title}</title>
    <!--[if mso]>
    <style type="text/css">
        body, table, td {{font-family: Arial, sans-serif !important;}}
    </style>
    <![endif]-->
</head>
<body style="margin: 0; padding: 0; background-color: #f5f7fa; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;">
    <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="background-color: #f5f7fa;">
        <tr>
            <td align="center" style="padding: 40px 20px;">
                <!-- Main Container -->
                <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="600" style="max-width: 600px; background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); overflow: hidden;">
                    
                    <!-- Header -->
                    <tr>
                        <td style="background: linear-gradient(135deg, #87CEEB 0%, #5BA8D3 100%); padding: 50px 30px; text-align: center;">
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                <tr>
                                    <td align="center">
                                        <h1 style="margin: 0; font-size: 36px; font-weight: 800; color: #ffffff; letter-spacing: 2px; text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);">
                                            <span style="color: #ffffff;">the</span><span style="color: #FFD700; text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);">XL</span> <span style="color: #FFD700; text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);">gym</span><span style="font-size: 18px; vertical-align: super;">®</span>
                                        </h1>
                                        <p style="margin: 10px 0 0 0; font-size: 16px; font-style: italic; color: rgba(255, 255, 255, 0.95); font-weight: 500;">Fitness is life</p>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    
                    <!-- Content Area -->
                    <tr>
                        <td style="padding: 40px 35px; background-color: #ffffff;">
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                <!-- Title -->
                                <tr>
                                    <td style="padding-bottom: 20px;">
                                        <h2 style="margin: 0; font-size: 28px; font-weight: 800; color: #1a202c; line-height: 1.3; letter-spacing: -0.5px;">
                                            {title}
                                        </h2>
                                    </td>
                                </tr>
                                
                                <!-- Greeting -->
                                <tr>
                                    <td style="padding-bottom: 20px;">
                                        <p style="margin: 0; font-size: 16px; color: #4a5568; line-height: 1.6; font-weight: 500;">
                                            {greeting}
                                        </p>
                                    </td>
                                </tr>
                                
                                <!-- Main Content -->
                                <tr>
                                    <td style="padding-bottom: 30px;">
                                        <div style="font-size: 15px; color: #2d3748; line-height: 1.8;">
                                            {main_content}
                                        </div>
                                    </td>
                                </tr>
                                
                                <!-- Call to Action Button (if provided) -->
                                {cta_html}
                                
                                <!-- Divider -->
                                <tr>
                                    <td style="padding: 20px 0;">
                                        <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                            <tr>
                                                <td style="border-top: 2px solid #e2e8f0;"></td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                
                                <!-- Footer Text (if provided) -->
                                {footer_html}
                            </table>
                        </td>
                    </tr>
                    
                    <!-- Footer -->
                    <tr>
                        <td style="background: linear-gradient(180deg, #f7fafc 0%, #edf2f7 100%); padding: 40px 30px; text-align: center; border-top: 2px solid #e2e8f0;">
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                <tr>
                                    <td style="padding-bottom: 20px;">
                                        <p style="margin: 0; font-size: 16px; font-weight: 700; color: #2d3748; letter-spacing: 0.5px;">
                                            TheXL Gym
                                        </p>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="padding-bottom: 15px;">
                                        <p style="margin: 0; font-size: 14px; color: #4a5568; line-height: 1.8;">
                                            <strong style="color: #2d3748;">📍 Address:</strong><br>
                                            Kisan Chowk, Market Yard<br>
                                            South Shivaji Nagar 2, Sangli 416 416
                                        </p>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="padding-bottom: 20px;">
                                        <p style="margin: 0; font-size: 14px; color: #4a5568;">
                                            <strong style="color: #2d3748;">📧 Email:</strong> <a href="mailto:{CONTACT_EMAIL}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">{CONTACT_EMAIL}</a>
                                        </p>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="padding-top: 20px; border-top: 1px solid #e2e8f0;">
                                        <p style="margin: 0; font-size: 12px; color: #a0aec0;">
                                            © {current_year} TheXL Gym. All rights reserved.
                                        </p>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
    """
    return html.strip()


def get_welcome_email_template(
    member_name: str,
    membership_id: Optional[str] = None,
    membership_type: Optional[str] = None,
    start_date: Optional[str] = None
) -> tuple[str, str]:
    """
    Generate welcome email for new member registration with elegant table styling
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = "Welcome to TheXL Gym! 🎉"
    
    greeting = f"Dear {member_name},"
    
    main_content = f"""
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Welcome to <strong style="color: #87CEEB; font-size: 18px; font-weight: 700;">TheXL Gym</strong>! We're absolutely thrilled to have you as a member of our fitness family.
        </p>
        
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Your fitness journey starts now, and we're excited to be part of it. Our team is dedicated to helping you achieve your health and wellness goals.
        </p>
        
        {_get_membership_details_html(membership_id, membership_type, start_date)}
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.05) 0%, rgba(91, 168, 211, 0.05) 100%); border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #87CEEB;">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.7;">
                <strong style="color: #5BA8D3;">What's Next?</strong><br>
                Our fitness experts are here to guide you every step of the way. Whether you need help with your workout plan, nutrition advice, or have any questions, we're just a message away.
            </p>
        </div>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            We're here to support you every step of the way. If you have any questions or need assistance, please feel free to contact us at <a href="mailto:{CONTACT_EMAIL}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">{CONTACT_EMAIL}</a>.
        </p>
    """
    
    footer_text = "We're excited to be part of your fitness journey. Let's achieve greatness together!"
    
    html = get_email_base_template(
        title="Welcome to TheXL Gym!",
        greeting=greeting,
        main_content=main_content,
        footer_text=footer_text
    )
    
    return subject, html


def get_enquiry_thank_you_email_template(
    enquiry_name: str,
    enquiry_type: Optional[str] = None,
    membership_type_interested: Optional[str] = None,
    contact_phone: Optional[str] = None
) -> tuple[str, str]:
    """
    Generate thank you email for enquiry submission with elegant table styling
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = "Thank You for Visiting TheXL Gym! 🙏"
    
    greeting = f"Dear {enquiry_name},"
    
    # Build enquiry details table if we have additional info
    enquiry_details_html = ""
    if enquiry_type or membership_type_interested or contact_phone:
        rows = []
        if enquiry_type:
            rows.append(f"""<tr>
                        <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                            <strong style="color: #2d3748;">Enquiry Type:</strong>
                        </td>
                        <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                            {enquiry_type.replace('_', ' ').title()}
                        </td>
                    </tr>""")
        if membership_type_interested:
            membership_display = membership_type_interested.replace('_', ' ').title()
            if membership_display.lower() == 'diamond':
                membership_display = 'Diamond (FYFJ)'
            rows.append(f"""<tr>
                        <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                            <strong style="color: #2d3748;">Membership Interested:</strong>
                        </td>
                        <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                            {membership_display}
                        </td>
                    </tr>""")
        if contact_phone:
            rows.append(f"""<tr>
                        <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                            <strong style="color: #2d3748;">Contact Number:</strong>
                        </td>
                        <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                            {contact_phone}
                        </td>
                    </tr>""")
        
        if rows:
            enquiry_details_html = f"""
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.08) 0%, rgba(91, 168, 211, 0.08) 100%); border-radius: 10px; padding: 25px; margin: 25px 0; border: 2px solid rgba(135, 206, 235, 0.2);">
            <h3 style="margin: 0 0 20px 0; font-size: 19px; font-weight: 700; color: #5BA8D3; text-align: center; letter-spacing: 0.5px;">
                Your Enquiry Details
            </h3>
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="border-collapse: collapse;">
                {''.join(rows)}
            </table>
        </div>
            """
    
    main_content = f"""
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Thank you for visiting <strong style="color: #87CEEB; font-size: 18px; font-weight: 700;">TheXL Gym</strong> and taking the time to submit your enquiry!
        </p>
        
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            We're excited that you're interested in joining our fitness community. Our team has received your enquiry and will get back to you soon with more information about our membership plans, state-of-the-art facilities, and personalized services.
        </p>
        
        {enquiry_details_html}
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.05) 0%, rgba(91, 168, 211, 0.05) 100%); border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #87CEEB;">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.7;">
                <strong style="color: #5BA8D3;">What's Next?</strong><br>
                Our fitness experts will review your enquiry and contact you within <strong style="color: #5BA8D3;">24-48 hours</strong> to discuss how we can help you achieve your fitness goals.
            </p>
        </div>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            We're here to help you achieve your fitness goals and look forward to welcoming you to <strong style="color: #87CEEB;">TheXL Gym</strong> family.
        </p>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            If you have any immediate questions or need assistance, please feel free to contact us at <a href="mailto:{CONTACT_EMAIL}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">{CONTACT_EMAIL}</a> or visit us at our location.
        </p>
    """
    
    footer_text = "We're looking forward to helping you start your fitness journey!"
    
    html = get_email_base_template(
        title="Thank You for Your Enquiry!",
        greeting=greeting,
        main_content=main_content,
        footer_text=footer_text
    )
    
    return subject, html


def get_payment_receipt_email_template(
    member_name: str,
    amount: float,
    invoice_number: str,
    transaction_id: str,
    payment_date: str,
    payment_method: str,
    payment_type: str
) -> tuple[str, str]:
    """
    Generate payment receipt email template
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = f"Payment Receipt - Invoice {invoice_number} ✅"
    
    greeting = f"Dear {member_name},"
    
    # Format amount with Indian currency format
    formatted_amount = f"₹{amount:,.2f}"
    
    # Format payment date
    try:
        from datetime import datetime
        if isinstance(payment_date, str):
            date_obj = datetime.fromisoformat(payment_date.replace('Z', '+00:00'))
        else:
            date_obj = payment_date
        formatted_date = date_obj.strftime('%d %B %Y')
    except:
        formatted_date = payment_date
    
    # Format payment method
    payment_method_display = payment_method.replace('_', ' ').title()
    
    main_content = f"""
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Thank you for your payment! We have successfully received your payment of <strong style="color: #10B981; font-size: 20px; font-weight: 700;">{formatted_amount}</strong>.
        </p>
        
        <div style="background: linear-gradient(135deg, rgba(16, 185, 129, 0.08) 0%, rgba(5, 150, 105, 0.08) 100%); border-radius: 10px; padding: 25px; margin: 25px 0; border: 2px solid rgba(16, 185, 129, 0.2);">
            <h3 style="margin: 0 0 20px 0; font-size: 19px; font-weight: 700; color: #059669; text-align: center; letter-spacing: 0.5px;">
                Payment Details
            </h3>
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="border-collapse: collapse;">
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(16, 185, 129, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Invoice Number:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(16, 185, 129, 0.15); text-align: right;">
                        {invoice_number}
                    </td>
                </tr>
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(16, 185, 129, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Transaction ID:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(16, 185, 129, 0.15); text-align: right; word-break: break-all;">
                        {transaction_id}
                    </td>
                </tr>
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(16, 185, 129, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Payment Date:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(16, 185, 129, 0.15); text-align: right;">
                        {formatted_date}
                    </td>
                </tr>
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(16, 185, 129, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Payment Method:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(16, 185, 129, 0.15); text-align: right;">
                        {payment_method_display}
                    </td>
                </tr>
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(16, 185, 129, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Payment Type:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(16, 185, 129, 0.15); text-align: right;">
                        {payment_type}
                    </td>
                </tr>
                <tr>
                    <td style="padding: 15px; font-size: 16px; color: #2d3748; background-color: rgba(16, 185, 129, 0.1); border-top: 2px solid rgba(16, 185, 129, 0.3);">
                        <strong style="color: #059669;">Total Amount Paid:</strong>
                    </td>
                    <td style="padding: 15px; font-size: 22px; color: #10B981; font-weight: 700; background-color: rgba(16, 185, 129, 0.1); border-top: 2px solid rgba(16, 185, 129, 0.3); text-align: right;">
                        {formatted_amount}
                    </td>
                </tr>
            </table>
        </div>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            If you have any questions about this payment or need assistance, please feel free to contact us at <a href="mailto:{CONTACT_EMAIL}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">{CONTACT_EMAIL}</a>.
        </p>
    """
    
    footer_text = "Thank you for being a valued member of TheXL Gym family!"
    
    html = get_email_base_template(
        title="Payment Receipt Confirmation",
        greeting=greeting,
        main_content=main_content,
        footer_text=footer_text
    )
    
    return subject, html


def get_user_credentials_email_template(
    user_name: str,
    email: str,
    password: str,
    role: str,
    location_name: Optional[str] = None,
    login_url: Optional[str] = None
) -> tuple[str, str]:
    """
    Generate welcome email with user credentials for new system users (employees/staff)
    Includes login credentials, role, and location in a beautiful table format
    Matches the design of enquiry and registration emails
    
    Args:
        user_name: Full name of the user
        email: User's email address (username)
        password: User's password (plain text - will be displayed in email)
        role: User's role (admin, front_desk, etc.)
        location_name: Optional location name (e.g., "Sangli Branch")
        login_url: Optional login URL for the system
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = "Welcome to TheXL Gym - Your Employee Account Credentials 🎉"
    
    greeting = f"Dear {user_name},"
    
    # Format role for display
    role_display = role.replace('_', ' ').title()
    if role_display.lower() == 'pt manager':
        role_display = 'PT Manager'
    elif role_display.lower() == 'front desk':
        role_display = 'Front Desk'
    elif role_display.lower() == 'back office':
        role_display = 'Back Office'
    elif role_display.lower() == 'cafe staff':
        role_display = 'Cafe Staff'
    elif role_display.lower() == 'studio manager':
        role_display = 'Studio Manager'
    elif role_display.lower() == 'floor supervisor':
        role_display = 'Floor Supervisor'
    
    # Default login URL if not provided
    if not login_url:
        login_url = "https://admin-panel-kappa-nine.vercel.app/login"
    
    # Build credentials table rows
    rows = [
        f"""<tr>
            <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                <strong style="color: #2d3748;">Your Name:</strong>
            </td>
            <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                {user_name}
            </td>
        </tr>""",
        f"""<tr>
            <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                <strong style="color: #2d3748;">Your Role:</strong>
            </td>
            <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                {role_display}
            </td>
        </tr>"""
    ]
    
    # Add location if provided
    if location_name:
        rows.append(f"""<tr>
            <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                <strong style="color: #2d3748;">Assigned Location:</strong>
            </td>
            <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                {location_name}
            </td>
        </tr>""")
    
    rows.extend([
        f"""<tr>
            <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                <strong style="color: #2d3748;">Email Address (Username):</strong>
            </td>
            <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right; word-break: break-all;">
                {email}
            </td>
        </tr>""",
        f"""<tr>
            <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                <strong style="color: #2d3748;">Password:</strong>
            </td>
            <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right; font-family: 'Courier New', monospace; letter-spacing: 1px;">
                {password}
            </td>
        </tr>""",
        f"""<tr>
            <td style="padding: 15px; font-size: 15px; color: #2d3748; background-color: rgba(135, 206, 235, 0.1); border-top: 2px solid rgba(135, 206, 235, 0.3);">
                <strong style="color: #5BA8D3;">Login URL:</strong>
            </td>
            <td style="padding: 15px; font-size: 14px; color: #87CEEB; font-weight: 600; background-color: rgba(135, 206, 235, 0.1); border-top: 2px solid rgba(135, 206, 235, 0.3); text-align: right; word-break: break-all;">
                <a href="{login_url}" style="color: #87CEEB; text-decoration: underline;">{login_url}</a>
            </td>
        </tr>"""
    ])
    
    main_content = f"""
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Welcome to <strong style="color: #87CEEB; font-size: 18px; font-weight: 700;">TheXL Gym</strong>! We are absolutely thrilled to have you as part of our team. We're happy to onboard you and excited to work together.
        </p>
        
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Your employee account has been successfully created, and you now have access to TheXL Gym management system. Below are your login credentials to get started.
        </p>
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.08) 0%, rgba(91, 168, 211, 0.08) 100%); border-radius: 10px; padding: 25px; margin: 25px 0; border: 2px solid rgba(135, 206, 235, 0.2);">
            <h3 style="margin: 0 0 20px 0; font-size: 19px; font-weight: 700; color: #5BA8D3; text-align: center; letter-spacing: 0.5px;">
                Your Account Credentials
            </h3>
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="border-collapse: collapse;">
                {''.join(rows)}
            </table>
        </div>
        
        <div style="background: linear-gradient(135deg, rgba(239, 68, 68, 0.05) 0%, rgba(220, 38, 38, 0.05) 100%); border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #EF4444;">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.7;">
                <strong style="color: #DC2626;">🔒 Security Reminder:</strong><br>
                Please keep your login credentials secure and do not share them with anyone. We recommend changing your password after your first login for enhanced security.
            </p>
        </div>
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.05) 0%, rgba(91, 168, 211, 0.05) 100%); border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #87CEEB;">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.7;">
                <strong style="color: #5BA8D3;">📋 Getting Started:</strong><br>
                Once you log in, you'll have access to all the features and tools available for your role. If you have any questions or need assistance navigating the system, our support team is here to help.
            </p>
        </div>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            We're excited to have you on board and look forward to working with you. If you have any questions or need assistance, please feel free to contact us at <a href="mailto:{CONTACT_EMAIL}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">{CONTACT_EMAIL}</a>.
        </p>
    """
    
    footer_text = "Welcome to TheXL Gym family! We're thrilled to have you as part of our team. Let's achieve greatness together!"
    
    html = get_email_base_template(
        title="Welcome to TheXL Gym - Your Employee Account is Ready!",
        greeting=greeting,
        main_content=main_content,
        footer_text=footer_text,
        cta_text="Login to Your Account",
        cta_link=login_url
    )
    
    return subject, html