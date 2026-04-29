using System;
using System.Web;
using System.Web.Mvc; 

namespace DOANMONHOC.Models
{
   
    public class AuthorizeRole : AuthorizeAttribute
    {
        private readonly string role;
        public AuthorizeRole(string role)
        {
            this.role = role;
        }

        protected override bool AuthorizeCore(HttpContextBase httpContext)
        {
            var sessionRole = httpContext.Session["Role"]?.ToString();
            return sessionRole == role;
        }

        protected override void HandleUnauthorizedRequest(AuthorizationContext filterContext)
        {
            filterContext.Result = new RedirectResult("/Account/Login");
        }
    }
}