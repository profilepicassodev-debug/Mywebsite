"""
Professional HTML Email Templates for TheXL Gym
Includes logo, brand colors, and beautiful responsive design
"""
import os
from typing import Optional

# Contact email for support and queries
CONTACT_EMAIL = "thexlgymsangli@gmail.com"

# Logo - Try to load as base64 first, then fallback to URL
# This ensures the logo displays in email clients that block external images
LOGO_DATA = ""
try:
    from app.services.logo_loader import get_logo_base64
    LOGO_DATA = get_logo_base64()
    import logging
    logger = logging.getLogger(__name__)
    if LOGO_DATA:
        logger.info("Logo loaded successfully as base64")
    else:
        logger.warning("Logo base64 loading returned empty, using URL fallback")
except Exception as e:
    import logging
    logger = logging.getLogger(__name__)
    logger.warning(f"Error loading logo as base64: {str(e)}")

# Fallback to URL if base64 loading fails or returns empty
if not LOGO_DATA:
    LOGO_DATA = os.getenv(
        "EMAIL_LOGO_URL",
        "https://thexlgym.com/TheXlGymlogo.png"
    )


def _get_membership_details_html(
    membership_id: Optional[str],
    membership_type: Optional[str],
    start_date: Optional[str]
) -> str:
    """Helper function to build membership details HTML"""
    if not (membership_id or membership_type or start_date):
        return ""
    
    rows = []
    if membership_id:
        rows.append(f"""<tr>
                    <td style="padding: 8px 0; font-size: 15px; color: #4a5568;">
                        <strong style="color: #2d3748;">Membership ID:</strong>
                    </td>
                    <td style="padding: 8px 0; font-size: 15px; color: #2d3748; font-weight: 600;">
                        {membership_id}
                    </td>
                </tr>""")
    if membership_type:
        rows.append(f"""<tr>
                    <td style="padding: 8px 0; font-size: 15px; color: #4a5568;">
                        <strong style="color: #2d3748;">Membership Type:</strong>
                    </td>
                    <td style="padding: 8px 0; font-size: 15px; color: #2d3748; font-weight: 600;">
                        {membership_type}
                    </td>
                </tr>""")
    if start_date:
        rows.append(f"""<tr>
                    <td style="padding: 8px 0; font-size: 15px; color: #4a5568;">
                        <strong style="color: #2d3748;">Start Date:</strong>
                    </td>
                    <td style="padding: 8px 0; font-size: 15px; color: #2d3748; font-weight: 600;">
                        {start_date}
                    </td>
                </tr>""")
    
    return f"""
        <div style="background-color: #f7fafc; border-left: 4px solid #87CEEB; padding: 20px; border-radius: 6px; margin: 20px 0;">
            <h3 style="margin: 0 0 15px 0; font-size: 18px; font-weight: 600; color: #2d3748;">
                Your Membership Details:
            </h3>
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" style="width: 100%;">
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
                    
                    <!-- Header with Logo -->
                    <tr>
                        <td style="background: linear-gradient(135deg, #87CEEB 0%, #5BA8D3 100%); padding: 50px 30px; text-align: center;">
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                <tr>
                                    <td align="center" style="padding-bottom: 25px;">
                                        <img src="{LOGO_DATA}" alt="TheXL Gym Logo" width="140" height="140" style="display: block; margin: 0 auto; border-radius: 50%; background-color: #ffffff; padding: 12px; box-shadow: 0 6px 20px rgba(0, 0, 0, 0.2); max-width: 140px; height: auto; border: 3px solid rgba(255, 255, 255, 0.3);" />
                                    </td>
                                </tr>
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
                        <td style="padding: 50px 40px; background-color: #ffffff;">
                            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%">
                                <!-- Title -->
                                <tr>
                                    <td style="padding-bottom: 25px;">
                                        <h2 style="margin: 0; font-size: 30px; font-weight: 800; color: #1a202c; line-height: 1.3; letter-spacing: -0.5px;">
                                            {title}
                                        </h2>
                                    </td>
                                </tr>
                                
                                <!-- Greeting -->
                                <tr>
                                    <td style="padding-bottom: 25px;">
                                        <p style="margin: 0; font-size: 17px; color: #4a5568; line-height: 1.7; font-weight: 500;">
                                            {greeting}
                                        </p>
                                    </td>
                                </tr>
                                
                                <!-- Main Content -->
                                <tr>
                                    <td style="padding-bottom: 35px;">
                                        <div style="font-size: 16px; color: #2d3748; line-height: 1.9;">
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
    Generate welcome email for new member registration
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = "Welcome to TheXL Gym! 🎉"
    
    greeting = f"Dear {member_name},"
    
    main_content = f"""
        <p style="margin: 0 0 20px 0;">
            Welcome to <strong style="color: #87CEEB;">TheXL Gym</strong>! We're absolutely thrilled to have you as a member of our fitness family.
        </p>
        
        <p style="margin: 0 0 20px 0;">
            Your fitness journey starts now, and we're excited to be part of it. Our team is dedicated to helping you achieve your health and wellness goals.
        </p>
        
        {_get_membership_details_html(membership_id, membership_type, start_date)}
        
        <p style="margin: 20px 0 0 0;">
            We're here to support you every step of the way. If you have any questions or need assistance, please don't hesitate to reach out to us.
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


def get_enquiry_thank_you_email_template(enquiry_name: str) -> tuple[str, str]:
    """
    Generate thank you email for enquiry submission
    
    Returns:
        tuple: (subject, html_content)
    """
    subject = "Thank You for Visiting TheXL Gym! 🙏"
    
    greeting = f"Dear {enquiry_name},"
    
    main_content = f"""
        <p style="margin: 0 0 20px 0;">
            Thank you for visiting <strong style="color: #87CEEB;">TheXL Gym</strong> and taking the time to submit your enquiry!
        </p>
        
        <p style="margin: 0 0 20px 0;">
            We're excited that you're interested in joining our fitness community. Our team has received your enquiry and will get back to you soon with more information about our membership plans, state-of-the-art facilities, and personalized services.
        </p>
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.1) 0%, rgba(91, 168, 211, 0.1) 100%); border-radius: 8px; padding: 20px; margin: 20px 0; border: 1px solid rgba(135, 206, 235, 0.3);">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.8;">
                <strong style="color: #87CEEB;">What's Next?</strong><br>
                Our fitness experts will review your enquiry and contact you within 24-48 hours to discuss how we can help you achieve your fitness goals.
            </p>
        </div>
        
        <p style="margin: 20px 0 0 0;">
            We're here to help you achieve your fitness goals and look forward to welcoming you to <strong style="color: #87CEEB;">TheXL Gym</strong> family.
        </p>
        
        <p style="margin: 20px 0 0 0;">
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

