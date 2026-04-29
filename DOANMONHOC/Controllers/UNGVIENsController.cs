using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class UNGVIENsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: UNGVIENs
        public ActionResult Index(string maVT)
        {
            var uNGVIENs = db.UNGVIENs.Include(u => u.VITRITUYENDUNG);

            if (!string.IsNullOrEmpty(maVT))
            {
                uNGVIENs = uNGVIENs.Where(u => u.MAVT == maVT);
                var vt = db.VITRITUYENDUNGs.Find(maVT);
                ViewBag.CurrentVT = vt != null ? vt.TENVT : "Không xác định";
                ViewBag.MaVT = maVT;
            }

            return View(uNGVIENs.OrderByDescending(u => u.NGAYNOP).ToList());
        }

  
        public ActionResult Create(string maVT = null)
        {
            ViewBag.MAVT = new SelectList(db.VITRITUYENDUNGs, "MAVT", "TENVT", maVT);
            var model = new UNGVIEN { NGAYNOP = DateTime.Now, TRANGTHAI = "Mới nộp" };
            return View(model);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAUV,HOTEN,SDT,EMAIL,DIACHI,NGAYNOP,CV_FILE,MAVT,TRANGTHAI")] UNGVIEN uNGVIEN)
        {
            if (ModelState.IsValid)
            {
                try
                {
                  
                    uNGVIEN.MAUV = uNGVIEN.MAUV.Trim();
                    db.UNGVIENs.Add(uNGVIEN);
                    db.SaveChanges();
                    TempData["Success"] = "Thêm ứng viên thành công!";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi lưu dữ liệu: " + ex.Message);
                }
            }

            ViewBag.MAVT = new SelectList(db.VITRITUYENDUNGs, "MAVT", "TENVT", uNGVIEN.MAVT);
            return View(uNGVIEN);
        }

 
        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            UNGVIEN uNGVIEN = db.UNGVIENs.Find(id.Trim());
            if (uNGVIEN == null) return HttpNotFound();

            ViewBag.MAVT = new SelectList(db.VITRITUYENDUNGs, "MAVT", "TENVT", uNGVIEN.MAVT);
            ViewBag.StatusList = new List<string> { "Mới nộp", "Đã PV", "Trúng tuyển", "Loại" };

            return View(uNGVIEN);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAUV,HOTEN,SDT,EMAIL,DIACHI,NGAYNOP,CV_FILE,MAVT,TRANGTHAI")] UNGVIEN uNGVIEN)
        {
            if (ModelState.IsValid)
            {
                uNGVIEN.MAUV = uNGVIEN.MAUV.Trim();
                db.Entry(uNGVIEN).State = EntityState.Modified;
                db.SaveChanges();
                TempData["Success"] = "Cập nhật ứng viên thành công!";
                return RedirectToAction("Index");
            }
            ViewBag.MAVT = new SelectList(db.VITRITUYENDUNGs, "MAVT", "TENVT", uNGVIEN.MAVT);
            return View(uNGVIEN);
        }

        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
       
            UNGVIEN uNGVIEN = db.UNGVIENs.Find(id.Trim());
            if (uNGVIEN == null) return HttpNotFound();
            return View(uNGVIEN);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                id = id.Trim();

               
                var ketQua = db.KETQUA_PHONGVAN.Where(kq => kq.MAUV == id);
                db.KETQUA_PHONGVAN.RemoveRange(ketQua);

                UNGVIEN uNGVIEN = db.UNGVIENs.Find(id);
                if (uNGVIEN != null)
                {
                    db.UNGVIENs.Remove(uNGVIEN);
                    db.SaveChanges();
                    TempData["Success"] = "Đã xóa ứng viên và dữ liệu liên quan!";
                }
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi hệ thống: " + ex.Message;
            }
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}