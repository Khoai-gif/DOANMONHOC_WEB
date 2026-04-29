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
    public class PHONGBANsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- HÀM KIỂM TRA QUYỀN ---
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // 1. INDEX: Ai cũng xem được danh sách phòng ban
        public ActionResult Index()
        {
            try
            {
                var phongbans = db.PHONGBANs.ToList();

                foreach (var pb in phongbans)
                {
                    // Đếm số lượng nhân viên đang làm việc thuộc phòng ban này
                    pb.SOLUONGNV = db.NHANVIENs.Count(nv => nv.MAPB == pb.MAPB && nv.TRANGTHAI.Contains("Đang làm việc"));
                }

                return View(phongbans);
            }
            catch (Exception ex)
            {
                return Content("Lỗi khi tải danh sách phòng ban: " + ex.Message);
            }
        }

        // 2. DETAILS: Xem chi tiết
        public ActionResult Details(string id)
        {
            try
            {
                if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

                PHONGBAN pHONGBAN = db.PHONGBANs.Find(id);
                if (pHONGBAN == null) return HttpNotFound();

                pHONGBAN.SOLUONGNV = db.NHANVIENs.Count(nv => nv.MAPB == id && nv.TRANGTHAI.Contains("Đang làm việc"));

                return View(pHONGBAN);
            }
            catch (Exception ex)
            {
                return Content("Lỗi khi xem chi tiết: " + ex.Message);
            }
        }

        // 3. CREATE: Chỉ Admin
        public ActionResult Create()
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền tạo phòng ban mới!";
                return RedirectToAction("Index");
            }
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAPB,TENPB,TRUONGPHONG,SOLUONGNV")] PHONGBAN pHONGBAN)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    if (db.PHONGBANs.Any(x => x.MAPB == pHONGBAN.MAPB))
                    {
                        ModelState.AddModelError("MAPB", "Mã phòng ban này đã tồn tại!");
                    }
                    else
                    {
                        db.PHONGBANs.Add(pHONGBAN);
                        db.SaveChanges();
                        return RedirectToAction("Index");
                    }
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi: " + ex.Message);
                }
            }
            return View(pHONGBAN);
        }

        // 4. EDIT: Chỉ Admin
        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền chỉnh sửa phòng ban!";
                return RedirectToAction("Index");
            }

            PHONGBAN pHONGBAN = db.PHONGBANs.Find(id);
            if (pHONGBAN == null) return HttpNotFound();
            return View(pHONGBAN);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAPB,TENPB,TRUONGPHONG,SOLUONGNV")] PHONGBAN pHONGBAN)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(pHONGBAN).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi cập nhật: " + ex.Message);
                }
            }
            return View(pHONGBAN);
        }

        // 5. DELETE: Chỉ Admin
        public ActionResult Delete(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            if (!IsAdmin())
            {
                TempData["Error"] = "User không có quyền xóa phòng ban!";
                return RedirectToAction("Index");
            }

            PHONGBAN pHONGBAN = db.PHONGBANs.Find(id);
            if (pHONGBAN == null) return HttpNotFound();
            return View(pHONGBAN);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            try
            {
                PHONGBAN pHONGBAN = db.PHONGBANs.Find(id);
                if (pHONGBAN != null)
                {
                    // Chặn xóa nếu vẫn còn nhân viên (kể cả nghỉ việc nhưng còn record)
                    if (db.NHANVIENs.Any(nv => nv.MAPB == id))
                    {
                        TempData["Error"] = "Không thể xóa! Phòng ban này vẫn còn dữ liệu nhân viên liên quan.";
                        return RedirectToAction("Index");
                    }

                    db.PHONGBANs.Remove(pHONGBAN);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi hệ thống khi xóa: " + ex.Message;
                return RedirectToAction("Index");
            }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing) db.Dispose();
            base.Dispose(disposing);
        }
    }
}