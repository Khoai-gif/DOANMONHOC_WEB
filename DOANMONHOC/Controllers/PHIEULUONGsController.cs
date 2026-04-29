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
    public class PHIEULUONGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";
        private string GetCurrentMaNV() => Session["MaNV"]?.ToString();

        // tự động tạo ma phiếu theo định dạng PL0001, PL0002,... bằng cách lấy mã phiếu cuối cùng trong database rồi tăng lên 1. Nếu không có phiếu nào thì bắt đầu từ PL0001. Cách này đảm bảo mã phiếu luôn tăng dần và không bị trùng lặp.
        private string GenerateMaPhieu()
        {
            try
            {
                var lastPhieu = db.PHIEULUONGs.OrderByDescending(p => p.MAPHIEU).FirstOrDefault();
                if (lastPhieu == null) return "PL0001";
                string lastMa = lastPhieu.MAPHIEU;
                if (lastMa.Length >= 6 && int.TryParse(lastMa.Substring(2), out int lastNumber))
                {
                    return "PL" + (lastNumber + 1).ToString("D4");
                }
                return "PL" + (db.PHIEULUONGs.Count() + 1).ToString("D4");
            }
            catch { return "PL" + Guid.NewGuid().ToString().Substring(0, 4).ToUpper(); }
        }

        // Gom đống dữ liệu thưởng phạt vào 1 API để khi tạo phiếu lương sẽ gọi API này để lấy thông tin tổng hợp về thưởng phạt, giờ nghỉ không phép, và tính toán tiền phạt nghỉ không phép luôn
        [HttpGet]
        public JsonResult GetNhanVienInfo(string manv, int thang, int nam)
        {
            try
            {
                var nv = db.NHANVIENs.Include(n => n.CHUCVU).FirstOrDefault(x => x.MANV == manv);
                if (nv != null)
                {
                    // Tính tổng thưởng & phạt hành chính trong tháng
                    var dsTP = db.THUONGPHAT_TONGHOP.Where(tp => tp.MANV == manv && tp.NGAY_APDUNG.Month == thang && tp.NGAY_APDUNG.Year == nam).ToList();
                    decimal tongThuong = (decimal)dsTP.Where(x => x.LOAI == "Thưởng").Sum(x => x.SOTIEN ?? 0);
                    decimal tongPhatCoDinh = (decimal)dsTP.Where(x => x.LOAI == "Phạt").Sum(x => x.SOTIEN ?? 0);

                    // 2. Tính số giờ nghỉ không phép và tổng giờ nghỉ trong tháng
                    var dsNghi = db.NGAY_PHEP.Where(p => p.MANV == manv && p.TRANGTHAI == "Đã duyệt"
                                && p.NGAY_BATDAU.Value.Month == thang && p.NGAY_BATDAU.Value.Year == nam).ToList();

                    double gioKhongPhep = dsNghi.Where(p => p.LOAI.Contains("Không")).Sum(p => p.SOGIO ?? 0);
                    double tongGioNghi = dsNghi.Sum(p => p.SOGIO ?? 0);

                    // 3. Tính tiền phạt nghỉ không phép & Tạo ghi chú công thức
                    decimal luongCB = nv.LUONGCB ?? 0;
                    decimal tienPhatNghi = 0;
                    string chiTietPhat = "";

                    if (gioKhongPhep > 0)
                    {
                        // Công thức phạt nghỉ không phép: (Lương CB / 208) * Số giờ nghỉ không phép. (Giả sử 1 tháng làm việc chuẩn là 208 giờ)
                        tienPhatNghi = Math.Round((luongCB / 208) * (decimal)gioKhongPhep);
                        chiTietPhat = $"Phạt nghỉ KP: {gioKhongPhep}h ({(luongCB / 208):N0}đ/h)";
                    }

                    // Ghi chú tổng hợp
                    string ghiChuTongHop = $"Thưởng: {tongThuong:N0}đ. ";
                    if (tongPhatCoDinh > 0) ghiChuTongHop += $"Phạt hành chính: {tongPhatCoDinh:N0}đ. ";
                    if (tienPhatNghi > 0) ghiChuTongHop += chiTietPhat;

                    return Json(new
                    {
                        success = true,
                        luongcb = luongCB,
                        phucap = nv.CHUCVU?.PHUCAP ?? 0,
                        tongThuong = tongThuong,
                        tongPhat = tongPhatCoDinh + tienPhatNghi,
                        soGioNghi = tongGioNghi,
                        ghiChuPhat = ghiChuTongHop // Ghi chú này sẽ được hiển thị ở form tạo phiếu lương để kế toán biết được chi tiết về các khoản thưởng phạt của nhân viên trong tháng đó
                    }, JsonRequestBehavior.AllowGet);
                }
                return Json(new { success = false });
            }
            catch (Exception ex) { return Json(new { success = false, message = ex.Message }); }
        }
        public ActionResult Index()
        {
            // Bước 1: Lấy mã nhân viên hiện tại từ session để lọc phiếu lương chỉ của nhân viên đó (nếu không phải admin)
            string currentMaNV = GetCurrentMaNV();

            var query = db.PHIEULUONGs.Include(p => p.NHANVIEN).AsQueryable();

            // Bước 2: Dùng biến trung gian trong Where
            query = query.Where(p => p.MANV == currentMaNV);

            var list = query.OrderByDescending(p => p.NAM).ThenByDescending(p => p.THANG) .ToList();
            return View(list);
        }

        public ActionResult Create()
        {
            if (!IsAdmin()) return RedirectToAction("Index");
            ViewBag.AutoMaPhieu = GenerateMaPhieu();
            ViewBag.MANV = new SelectList(db.NHANVIENs.Where(n => n.TRANGTHAI == "Đang làm việc"), "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(PHIEULUONG p)
        {
            if (ModelState.IsValid)
            {
                p.MAPHIEU = GenerateMaPhieu();
                // Tính toán: Tổng gộp = Lương cơ bản + Phụ cấp + Thưởng. Sau đó tính khấu trừ thuế 10% trên tổng gộp, và cuối cùng tính tổng lương thực nhận = Tổng gộp - Phạt - Khấu trừ thuế.
                decimal tongGop = (p.LUONGCB ?? 0) + (p.TONGPHUCAP ?? 0) + (p.TONGTHUONG ?? 0);
                p.KHAUTRU = Math.Round(tongGop * 0.1m); // Thuế 10%
                p.TONGLUONG = tongGop - (p.TONGPHAT ?? 0) - (p.KHAUTRU ?? 0);
               
                db.PHIEULUONGs.Add(p);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", p.MANV);
            return View(p);
        }

        public ActionResult Edit(string id)
        {
            if (!IsAdmin() || id == null) return RedirectToAction("Index");
            PHIEULUONG phieu = db.PHIEULUONGs.Find(id);
            if (phieu == null) return HttpNotFound();
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", phieu.MANV);
            return View(phieu);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(PHIEULUONG p)
        {
            if (ModelState.IsValid)
            {
              
                decimal tongGop = (p.LUONGCB ?? 0) + (p.TONGPHUCAP ?? 0) + (p.TONGTHUONG ?? 0);
                p.KHAUTRU = Math.Round(tongGop * 0.1m);
                p.TONGLUONG = tongGop - (p.TONGPHAT ?? 0) - (p.KHAUTRU ?? 0);

                db.Entry(p).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
               
            }
            return View(p);
        }

        public ActionResult Details(string id)
        {
            PHIEULUONG phieu = db.PHIEULUONGs.Include(p => p.NHANVIEN).FirstOrDefault(x => x.MAPHIEU == id);
            if (phieu == null || (!IsAdmin() && phieu.MANV != GetCurrentMaNV())) return RedirectToAction("Index");
            return View(phieu);
        }

        public ActionResult Delete(string id)
        {
            if (!IsAdmin() || id == null) return RedirectToAction("Index");
            PHIEULUONG phieu = db.PHIEULUONGs.Include(p => p.NHANVIEN).FirstOrDefault(x => x.MAPHIEU == id);
            return phieu == null ? (ActionResult)HttpNotFound() : View(phieu);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            PHIEULUONG phieu = db.PHIEULUONGs.Find(id);
            if (phieu != null) { db.PHIEULUONGs.Remove(phieu); db.SaveChanges(); }
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing) { if (disposing) db.Dispose(); base.Dispose(disposing); }
    }
}