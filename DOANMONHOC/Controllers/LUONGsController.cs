using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Data.Entity.Validation;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class LUONGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        private string GetCurrentMaNV() => Session["MaNV"]?.ToString();
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";


        public ActionResult Index(string searchString)
        {
            try
            {
                var query = db.V_BANG_LUONG_TONG_HOP.AsQueryable();

                if (!IsAdmin())
                {
                    string maNV = GetCurrentMaNV();
                    query = query.Where(l => l.MANV == maNV);
                }

                if (!string.IsNullOrEmpty(searchString))
                {
                    query = query.Where(l => l.MANV.Contains(searchString) || l.HOTEN.Contains(searchString));
                }

                ViewBag.CurrentFilter = searchString;
                return View(query.OrderByDescending(l => l.NAM).ThenByDescending(l => l.THANG).ToList());
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi tải danh sách lương: " + ex.Message;
                return View(new List<V_BANG_LUONG_TONG_HOP>());
            }
        }

       
        public ActionResult Details(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            var v_luong = db.V_BANG_LUONG_TONG_HOP.FirstOrDefault(l => l.MALUONG == id);
            if (v_luong == null) return HttpNotFound();

            if (!IsAdmin() && v_luong.MANV != GetCurrentMaNV())
            {
                TempData["Error"] = "k đc xem do k thuộc phân quyền !";
                return RedirectToAction("Index");
            }

            return View(v_luong);
        }


        public ActionResult Create()
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền lập bảng lương!";
                return RedirectToAction("Index");
            }
         
            ViewBag.MANV = new SelectList(db.NHANVIENs.Where(n => n.TRANGTHAI.Contains("làm việc")), "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MALUONG,MANV,THANG,NAM,PHUCAP,THUONG,KHAUTRU")] LUONG lUONG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    TinhToanChiTietLuong(lUONG);
                    db.LUONGs.Add(lUONG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã lập phiếu lương thành công cho nhân viên: " + lUONG.MANV;
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi khi lưu bảng lương: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", lUONG.MANV);
            return View(lUONG);
        }

  
        public ActionResult Edit(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            if (!IsAdmin())
            {
                TempData["Error"] = "Nhân viên không được tự sửa lương !";
                return RedirectToAction("Index");
            }

            LUONG lUONG = db.LUONGs.Find(id);
            if (lUONG == null) return HttpNotFound();

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", lUONG.MANV);
            return View(lUONG);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MALUONG,MANV,THANG,NAM,PHUCAP,THUONG,KHAUTRU")] LUONG lUONG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    TinhToanChiTietLuong(lUONG);
                    db.Entry(lUONG).State = EntityState.Modified;
                    db.SaveChanges();
                    TempData["Success"] = "Cập nhật bảng lương thành công!";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi cập nhật: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", lUONG.MANV);
            return View(lUONG);
        }
      
        public ActionResult Delete(int? id)
        {
            if (id == null || !IsAdmin())
            {
                TempData["Error"] = "Bạn không có quyền thực hiện thao tác này!";
                return RedirectToAction("Index");
            }

           
            var v_luong = db.V_BANG_LUONG_TONG_HOP.FirstOrDefault(l => l.MALUONG == id);
            if (v_luong == null) return HttpNotFound();

            return View(v_luong);
        }

     
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            try
            {
                LUONG lUONG = db.LUONGs.Find(id);
                if (lUONG != null)
                {
                    db.LUONGs.Remove(lUONG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã xóa dòng lương thành công!";
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi khi xóa: " + ex.Message;
                return RedirectToAction("Index");
            }
        }
      


        public JsonResult GetPhuCapTheoNV(string id)
        {
            if (string.IsNullOrEmpty(id)) return Json(0, JsonRequestBehavior.AllowGet);

            var nv = db.NHANVIENs.Include(n => n.CHUCVU).FirstOrDefault(x => x.MANV == id);
            var phuCap = nv?.CHUCVU?.PHUCAP ?? 0;

            return Json(phuCap, JsonRequestBehavior.AllowGet);
        }

        public JsonResult GetLuongCB(string id)
        {
            if (string.IsNullOrEmpty(id)) return Json(0, JsonRequestBehavior.AllowGet);

            var nv = db.NHANVIENs.Find(id);
            var luongCB = nv?.LUONGCB ?? 0;

            return Json(luongCB, JsonRequestBehavior.AllowGet);
        }

        
        private void TinhToanChiTietLuong(LUONG lUONG)
        {
            var nv = db.NHANVIENs.Find(lUONG.MANV);
            decimal luongGoc = nv?.LUONGCB ?? 0;
            lUONG.LUONGCB = luongGoc;

            int thang = lUONG.THANG ?? DateTime.Now.Month;
            int nam = lUONG.NAM ?? DateTime.Now.Year;

         
            double thucTeGio = db.CHAMCONG_TONGHOP
                .Where(cc => cc.MANV == lUONG.MANV && cc.NGAY.Month == thang && cc.NGAY.Year == nam && cc.TRANGTHAI == "DaDuyet")
                .AsEnumerable()
                .Sum(cc => (double)((cc.SOGIOCONG ?? 0) + (cc.GIOOT ?? 0) + (cc.SOGIOCONG_BS ?? 0)));

            lUONG.SOGIOLAMVIEC = (float)thucTeGio;

   
            decimal tienLuongTheoGio = (decimal)thucTeGio * (luongGoc / 208m);
            lUONG.TIENLUONG = Math.Round(tienLuongTheoGio, 0);

            lUONG.THUONG = lUONG.THUONG ?? 0;
            lUONG.KHAUTRU = lUONG.KHAUTRU ?? 0;
            lUONG.PHUCAP = lUONG.PHUCAP ?? 0;

            lUONG.TONGLUONG = lUONG.TIENLUONG + lUONG.PHUCAP + lUONG.THUONG - lUONG.KHAUTRU;
        }

        protected override void Dispose(bool disposing) { if (disposing) db.Dispose(); base.Dispose(disposing); }
    }
}