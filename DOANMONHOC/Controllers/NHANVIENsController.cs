using DOANMONHOC.Models;
using OfficeOpenXml;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.IO;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;

namespace DOANMONHOC.Controllers
{
    public class NHANVIENsController : Controller
    {
        private readonly QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- CÁC HÀM TIỆN ÍCH KIỂM TRA QUYỀN ---
        private string GetCurrentMaNV() => Session["MaNV"]?.ToString();
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // 1. INDEX: Hiển thị danh sách (Admin thấy hết, User thấy chính mình)
        public ActionResult Index(string searchString)
        {
            try
            {
                var query = db.V_NHANSU_TONGHOP.AsQueryable();

                if (!IsAdmin())
                {
                    string maNVHienTai = GetCurrentMaNV();
                    query = query.Where(nv => nv.MANV == maNVHienTai);
                }

                if (!String.IsNullOrEmpty(searchString))
                {
                    query = query.Where(s => s.HOTEN.Contains(searchString));
                }

                var listResult = query.ToList();

               
                ViewBag.TongNV = listResult.Count;
                ViewBag.DangLam = listResult.Count(nv => nv.TRANGTHAI_NV != null && nv.TRANGTHAI_NV.Contains("Đang làm việc"));
                ViewBag.DaNghi = listResult.Count - ViewBag.DangLam;

                ViewBag.CurrentFilter = searchString;
                return View(listResult);
            }
            catch (Exception ex)
            {
                return Content("Lỗi khi tải danh sách: " + ex.Message);
            }
        }

        // 2. DETAILS: Xem chi tiết hồ sơ
        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            if (!IsAdmin() && id != GetCurrentMaNV())
            {
                TempData["Error"] = "User không có quyền xem hồ sơ người khác!";
                return RedirectToAction("Index");
            }

            var nHANVIEN = db.V_NHANSU_TONGHOP.FirstOrDefault(x => x.MANV == id);
            if (nHANVIEN == null) return HttpNotFound();

            return View(nHANVIEN);
        }

        // 3. CREATE: Thêm mới (Chỉ Admin)
        public ActionResult Create()
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền thêm nhân viên!";
                return RedirectToAction("Index");
            }
            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV");
            ViewBag.MAPB = new SelectList(db.PHONGBANs, "MAPB", "TENPB");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANV,HOTEN,GIOITINH,NGAYSINH,SDT,EMAIL,DIACHI,MAPB,MACV,TRINHDO,NGAYVAOLAM,LUONGCB,TRANGTHAI,LoaiNV")] NHANVIEN nHANVIEN)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                if (db.NHANVIENs.Any(x => x.MANV == nHANVIEN.MANV))
                {
                    ModelState.AddModelError("MANV", "Mã nhân viên đã tồn tại!");
                }
                else
                {
                    db.NHANVIENs.Add(nHANVIEN);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
            }
            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV", nHANVIEN.MACV);
            ViewBag.MAPB = new SelectList(db.PHONGBANs, "MAPB", "TENPB", nHANVIEN.MAPB);
            return View(nHANVIEN);
        }

        // 4. EDIT: Sửa hồ sơ (Chỉ Admin)
        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới được sửa hồ sơ!";
                return RedirectToAction("Index");
            }

            NHANVIEN nHANVIEN = db.NHANVIENs.Find(id);
            if (nHANVIEN == null) return HttpNotFound();

            ViewBag.MACV = new SelectList(db.CHUCVUs, "MACV", "TENCV", nHANVIEN.MACV);
            ViewBag.MAPB = new SelectList(db.PHONGBANs, "MAPB", "TENPB", nHANVIEN.MAPB);
            return View(nHANVIEN);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(NHANVIEN nHANVIEN, HttpPostedFileBase ImageUpload)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                if (ImageUpload != null && ImageUpload.ContentLength > 0)
                {
                    string fileName = Path.GetFileName(ImageUpload.FileName);
                    string path = Path.Combine(Server.MapPath("~/Content/Images/"), fileName);
                    ImageUpload.SaveAs(path);
                    nHANVIEN.HINHANH = "~/Content/Images/" + fileName;
                }
                else
                {
                    var oldEntity = db.NHANVIENs.AsNoTracking().FirstOrDefault(x => x.MANV == nHANVIEN.MANV);
                    if (oldEntity != null) nHANVIEN.HINHANH = oldEntity.HINHANH;
                }

                db.Entry(nHANVIEN).State = EntityState.Modified;
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            return View(nHANVIEN);
        }

        // 5. DELETE: Xóa nhân viên (Chỉ Admin)
        public ActionResult Delete(string id)
        {
            if (id == null || !IsAdmin()) return RedirectToAction("Index");

            NHANVIEN nHANVIEN = db.NHANVIENs.Find(id);
            if (nHANVIEN == null) return HttpNotFound();
            return View(nHANVIEN);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);
            try
            {
                NHANVIEN nHANVIEN = db.NHANVIENs.Find(id);
                if (nHANVIEN != null)
                {
                    db.NHANTHANs.RemoveRange(db.NHANTHANs.Where(nt => nt.MANV == id));
                    db.HOPDONGs.RemoveRange(db.HOPDONGs.Where(h => h.MANV == id));
                    db.NHANVIENs.Remove(nHANVIEN);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch
            {
                TempData["Error"] = "Không thể xóa do có dữ liệu liên quan!";
                return RedirectToAction("Index");
            }
        }

        // 6. BÁO CÁO THÂM NIÊN
        public ActionResult BaoCaoThamNien()
        {
            var query = db.V_NHANSU_TONGHOP.Where(nv => nv.THAMNIEN_NAM >= 5);
            if (!IsAdmin())
            {
                string myID = GetCurrentMaNV();
                query = query.Where(nv => nv.MANV == myID);
            }
            return View(query.ToList());
        }

        // 7. EXPORT EXCEL: Xuất dữ liệu theo quyền
        public ActionResult ExportToExcel()
        {
            try
            {
                string maNVLogged = GetCurrentMaNV();
                bool isAdmin = IsAdmin();

                var query = db.NHANVIENs.Include(n => n.PHONGBAN).AsQueryable();
                if (!isAdmin)
                {
                    query = query.Where(n => n.MANV == maNVLogged);
                }

                var list = query.ToList();

                using (ExcelPackage pck = new ExcelPackage())
                {
                    ExcelWorksheet ws = pck.Workbook.Worksheets.Add("Danh Sách");
                    ws.Cells["A1"].Value = "Mã NV";
                    ws.Cells["B1"].Value = "Họ Tên";
                    ws.Cells["C1"].Value = "Số Điện Thoại";
                    ws.Cells["D1"].Value = "Phòng Ban";
                    ws.Cells["E1"].Value = "Trạng Thái";

                    using (var range = ws.Cells["A1:E1"])
                    {
                        range.Style.Font.Bold = true;
                        range.Style.Fill.PatternType = OfficeOpenXml.Style.ExcelFillStyle.Solid;
                        range.Style.Fill.BackgroundColor.SetColor(System.Drawing.Color.LightSkyBlue);
                    }

                    int row = 2;
                    foreach (var item in list)
                    {
                        ws.Cells["A" + row].Value = item.MANV;
                        ws.Cells["B" + row].Value = item.HOTEN;
                        ws.Cells["C" + row].Value = item.SDT;
                        ws.Cells["D" + row].Value = item.PHONGBAN?.TENPB;
                        ws.Cells["E" + row].Value = item.TRANGTHAI;
                        row++;
                    }

                    ws.Cells.AutoFitColumns();
                    var fileContents = pck.GetAsByteArray();
                    string fileName = isAdmin ? "DanhSachFull.xlsx" : $"ThongTin_{maNVLogged}.xlsx";

                    return File(fileContents, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", fileName);
                }
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi xuất Excel: " + ex.Message;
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