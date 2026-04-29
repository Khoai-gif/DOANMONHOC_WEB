using DOANMONHOC.Models;
using DOANMONHOC.Models.Hash;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
// Nhớ thêm namespace chứa file PasswordHasher.cs của ông vào đây
// Ví dụ: using DOANMONHOC.Models; 

namespace DOANMONHOC.Controllers
{
    public class AccountController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();
       
        public ActionResult Login()
        {
            if (Session["Role"] != null)
            {
                return RedirectToAction("Index", "Home");
            }
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(string username, string password)
        {
          

            var user = db.TAIKHOANNHANVIENs.SingleOrDefault(u => u.TENDANGNHAP == username);

            if (user != null)
            {
                
                if (PasswordHasher.Verify(password, user.MATKHAU))
                {
                    
                    Session["Role"] = user.QUYEN;
                    Session["MaNV"] = user.MANV;

                    if (user.NHANVIEN != null)
                    {
                        Session["HoTen"] = user.NHANVIEN.HOTEN;
                    }
                    else
                    {
                        Session["HoTen"] = user.TENDANGNHAP;
                    }

                    return RedirectToAction("Index", "Home");
                }
            }

         
            ViewBag.Error = "⚠ Tài khoản hoặc mật khẩu không chính xác!";
            return View();
        }

        public ActionResult Logout()
        {
            Session.Clear();
            Session.Abandon();
            return RedirectToAction("Login");
        }
    }
}