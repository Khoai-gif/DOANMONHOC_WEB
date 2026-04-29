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
    public class THONGTINBAOHIEMsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- CÁC HÀM TIỆN ÍCH KIỂM TRA QUYỀN ---
        private string GetCurrentMaNV() => Session["MaNV"]?.ToString();
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // 1. INDEX: Lọc theo quyền
        public ActionResult Index()
        {
            try
            {
                var query = db.THONGTINBAOHIEMs.Include(t => t.NHANVIEN).AsQueryable();

                // Nếu không phải Admin thì chỉ thấy bảo hiểm của mình
                if (!IsAdmin())
                {
                    string maNV = GetCurrentMaNV();
                    query = query.Where(t => t.MANV == maNV);
                }

                var listResult = query.OrderBy(t => t.NHANVIEN.HOTEN).ToList();
                return View(listResult);
            }
            catch (Exception ex)
            {
                return Content("Lỗi khi tải thông tin bảo hiểm: " + ex.Message);
            }
        }

        // 2. CREATE: Chỉ Admin mới được tạo
        public ActionResult Create()
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền thêm thông tin bảo hiểm!";
                return RedirectToAction("Index");
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANV,LOAIBAOHIEM,SOBAOHIEM,THOIHAN,TRANGTHAI")] THONGTINBAOHIEM tHONGTINBAOHIEM)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    // Kiểm tra xem nhân viên này đã có bảo hiểm loại này chưa (tránh trùng lặp)
                    if (db.THONGTINBAOHIEMs.Any(x => x.MANV == tHONGTINBAOHIEM.MANV && x.SOBAOHIEM == tHONGTINBAOHIEM.SOBAOHIEM))
                    {
                        ModelState.AddModelError("", "Số bảo hiểm này đã tồn tại trên hệ thống!");
                    }
                    else
                    {
                        db.THONGTINBAOHIEMs.Add(tHONGTINBAOHIEM);
                        db.SaveChanges();
                        return RedirectToAction("Index");
                    }
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi hệ thống: " + ex.Message);
                }
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINBAOHIEM.MANV);
            return View(tHONGTINBAOHIEM);
        }

        // 3. EDIT: Chỉ Admin mới được sửa
        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            if (!IsAdmin())
            {
                TempData["Error"] = "Ông không có quyền chỉnh sửa thông tin bảo hiểm!";
                return RedirectToAction("Index");
            }

            THONGTINBAOHIEM tHONGTINBAOHIEM = db.THONGTINBAOHIEMs.Find(id);
            if (tHONGTINBAOHIEM == null) return HttpNotFound();

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINBAOHIEM.MANV);
            return View(tHONGTINBAOHIEM);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MANV,LOAIBAOHIEM,SOBAOHIEM,THOIHAN,TRANGTHAI")] THONGTINBAOHIEM tHONGTINBAOHIEM)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(tHONGTINBAOHIEM).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi cập nhật: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", tHONGTINBAOHIEM.MANV);
            return View(tHONGTINBAOHIEM);
        }

        // 4. DELETE: Chỉ Admin mới được xóa
        public ActionResult Delete(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            if (!IsAdmin())
            {
                TempData["Error"] = "User không có quyền xóa dữ liệu này!";
                return RedirectToAction("Index");
            }

            THONGTINBAOHIEM tHONGTINBAOHIEM = db.THONGTINBAOHIEMs.Find(id);
            if (tHONGTINBAOHIEM == null) return HttpNotFound();
            return View(tHONGTINBAOHIEM);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            try
            {
                THONGTINBAOHIEM tHONGTINBAOHIEM = db.THONGTINBAOHIEMs.Find(id);
                if (tHONGTINBAOHIEM != null)
                {
                    db.THONGTINBAOHIEMs.Remove(tHONGTINBAOHIEM);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi khi xóa: " + ex.Message;
                return RedirectToAction("Index");
            }
        }
       
        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

          
            if (!IsAdmin() && id != GetCurrentMaNV())
            {
                TempData["Error"] = "Ông không có quyền xem bảo hiểm của người khác!";
                return RedirectToAction("Index");
            }

            THONGTINBAOHIEM tHONGTINBAOHIEM = db.THONGTINBAOHIEMs.Include(t => t.NHANVIEN).FirstOrDefault(x => x.MANV == id);

            if (tHONGTINBAOHIEM == null) return HttpNotFound();

            return View(tHONGTINBAOHIEM);
        }
        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}