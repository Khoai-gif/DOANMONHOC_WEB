using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class CHAMCONG_TONGHOPsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- HÀM HỖ TRỢ LẤY THÔNG TIN NHÂN VIÊN HIỆN TẠI VÀ KIỂM TRA QUYỀN ---
        private string GetCurrentMaNV() => Session["MaNV"]?.ToString();
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // --- 1. VIEW CHECK-IN/OUT BẰNG FACE ID (DÙNG CHO NHÂN VIÊN) ---
        public ActionResult FaceID()
        {
            if (string.IsNullOrEmpty(GetCurrentMaNV())) return RedirectToAction("Login", "Account");
            return View();
        }

        // --- 2. LOGIC TÍNH GIỜ CÔNG (ÉP 8H NẾU XONG SỚM) ---
        private void TinhGioCong(CHAMCONG_TONGHOP c)
        {
            if (c.GIOVAO.HasValue && c.GIORA.HasValue)
            {
                // Nếu có ghi chú "Xong sớm" hoặc "Hoàn thành", ép giờ công là 8h
                if (c.GHICHU != null && (c.GHICHU.Contains("Xong sớm") || c.GHICHU.Contains("Hoàn thành")))
                {
                    c.SOGIOCONG = 8.0;
                }
                else
                {
                    // TÍNH THỰC TẾ: (Ra - Vào) - 1h nghỉ trưa nếu làm trên 5 tiếng
                    var duration = c.GIORA.Value - c.GIOVAO.Value;
                    double totalHours = duration.TotalHours;
                    double calculated = totalHours > 5 ? totalHours - 1 : totalHours;
                    c.SOGIOCONG = Math.Round(calculated, 2);
                }
            }
            // Giờ tăng ca (nếu có)
            if (c.GIOVAO_BS.HasValue && c.GIORA_BS.HasValue)
            {
                c.SOGIOCONG_BS = Math.Round((c.GIORA_BS.Value - c.GIOVAO_BS.Value).TotalHours, 2);
            }
        }

        // --- 3. FACE ID XỬ LÝ CHECK-IN/OUT ---
        [HttpPost]
        public JsonResult CheckInFace(string ghiChu)
        {
            try
            {
                string maNV = GetCurrentMaNV();
                if (string.IsNullOrEmpty(maNV)) return Json(new { success = false, message = "Hết phiên đăng nhập!" });

                DateTime ngay = DateTime.Today;
                var record = db.CHAMCONG_TONGHOP.FirstOrDefault(x => x.MANV == maNV && x.NGAY == ngay);

                if (record == null)
                {
                    record = new CHAMCONG_TONGHOP
                    {
                        MANV = maNV,
                        NGAY = ngay,
                        GIOVAO = DateTime.Now.TimeOfDay,
                        TRANGTHAI = "ChoDuyet",
                        GHICHU = ghiChu
                    };
                    db.CHAMCONG_TONGHOP.Add(record);
                }
                else
                {
                    record.GIORA = DateTime.Now.TimeOfDay;
                    if (!string.IsNullOrEmpty(ghiChu)) record.GHICHU = ghiChu;
                    TinhGioCong(record);
                }
                db.SaveChanges();
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, message = ex.Message }); }
        }

        /// --- 4. CÁC ACTION CRUD THÔNG THƯỜNG (QUẢN TRỊ VIÊN MỚI ĐƯỢC PHÉP) ---
        public ActionResult Index()
        {
            var query = db.CHAMCONG_TONGHOP.Include(c => c.NHANVIEN).AsQueryable();
            if (!IsAdmin())
            {
                string maNV = GetCurrentMaNV();
                query = query.Where(c => c.MANV == maNV);
            }
            return View(query.OrderByDescending(c => c.NGAY).ToList());
        }

        public ActionResult Create()
        {
            if (!IsAdmin()) return RedirectToAction("Index");
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(CHAMCONG_TONGHOP c)
        {
            if (ModelState.IsValid)
            {
                TinhGioCong(c);
                db.CHAMCONG_TONGHOP.Add(c);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", c.MANV);
            return View(c);
        }
        public ActionResult Details(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            CHAMCONG_TONGHOP c = db.CHAMCONG_TONGHOP.Find(id);
            if (c == null) return HttpNotFound();
            return View(c);
        }
        public ActionResult Edit(int? id)
        {
            if (id == null || !IsAdmin()) return RedirectToAction("Index");
            CHAMCONG_TONGHOP c = db.CHAMCONG_TONGHOP.Find(id);
            if (c == null) return HttpNotFound();
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", c.MANV);
            return View(c);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(CHAMCONG_TONGHOP c)
        {
            if (ModelState.IsValid)
            {
                TinhGioCong(c);
                db.Entry(c).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", c.MANV);
            return View(c);
        }

        public ActionResult Delete(int? id)
        {
            if (id == null || !IsAdmin()) return RedirectToAction("Index");
            CHAMCONG_TONGHOP c = db.CHAMCONG_TONGHOP.Find(id);
            return c == null ? (ActionResult)HttpNotFound() : View(c);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            CHAMCONG_TONGHOP c = db.CHAMCONG_TONGHOP.Find(id);
            db.CHAMCONG_TONGHOP.Remove(c);
            db.SaveChanges();
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing) { if (disposing) db.Dispose(); base.Dispose(disposing); }
    }
}