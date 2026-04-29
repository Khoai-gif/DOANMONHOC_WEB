using DOANMONHOC.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;

namespace DOANMONHOC.Controllers
{
    public class HomeController : Controller
    {
        
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        public ActionResult Index()
        {
           
            ViewBag.TongNhanSu = db.NHANVIENs.Count();

          
            ViewBag.NhanVienDangLam = db.NHANVIENs.ToList() 
                .Count(nv => nv.TRANGTHAI != null &&
                             nv.TRANGTHAI.Trim().ToLower().Contains("đang làm việc"));

           
            ViewBag.NhanVienDaNghi = db.NHANVIENs.ToList()
                .Count(nv => nv.TRANGTHAI != null &&
                             nv.TRANGTHAI.Trim().ToLower().Contains("đã nghỉ"));

            return View();
        }
        public ActionResult About()
        {
            ViewBag.Message = "Your application description page.";
            return View();
        }

        public ActionResult Contact()
        {
            ViewBag.Message = "Your contact page.";
            return View();
        }

       
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}