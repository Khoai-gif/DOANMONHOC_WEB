using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Data.Entity.Validation;
using System.Linq;
using System.Net;
using System.Web.Mvc;
using DOANMONHOC.Models;

namespace DOANMONHOC.Controllers
{
    public class NGAY_PHEPsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: NGAY_PHEPs
        public ActionResult Index()
        {
            try
            {
                return View(db.NGAY_PHEP.Include(n => n.NHANVIEN).ToList());
            }
            catch (Exception ex)
            {
                return Content("Lỗi tải danh sách nghỉ phép: " + ex.Message);
            }
        }

        // GET: NGAY_PHEPs/Create
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAPHEP,MANV,LOAI,NGAY_BATDAU,NGAY_KETTHUC,SOGIO,LYDO,TRANGTHAI,NGAYTAO")] NGAY_PHEP nGAY_PHEP)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    nGAY_PHEP.TRANGTHAI = nGAY_PHEP.TRANGTHAI ?? "Chờ duyệt";
                    nGAY_PHEP.NGAYTAO = DateTime.Now;
                    db.NGAY_PHEP.Add(nGAY_PHEP);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (DbEntityValidationException dbEx)
                {
                    foreach (var valErrors in dbEx.EntityValidationErrors)
                    {
                        foreach (var error in valErrors.ValidationErrors)
                        {
                            ModelState.AddModelError("", "Lỗi dữ liệu: " + error.ErrorMessage);
                        }
                    }
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Không thể tạo đơn nghỉ phép. Lỗi: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nGAY_PHEP.MANV);
            return View(nGAY_PHEP);
        }
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            // Tìm đơn nghỉ phép theo mã ID (Bảng NGAY_PHEP)
            NGAY_PHEP nGAY_PHEP = db.NGAY_PHEP.Find(id);
            if (nGAY_PHEP == null)
            {
                return HttpNotFound();
            }
            return View(nGAY_PHEP);
        }
        // GET: NGAY_PHEPs/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            NGAY_PHEP nGAY_PHEP = db.NGAY_PHEP.Find(id);
            if (nGAY_PHEP == null) return HttpNotFound();
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nGAY_PHEP.MANV);
            return View(nGAY_PHEP);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAPHEP,MANV,LOAI,NGAY_BATDAU,NGAY_KETTHUC,SOGIO,LYDO,TRANGTHAI,NGAYTAO")] NGAY_PHEP nGAY_PHEP)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(nGAY_PHEP).State = EntityState.Modified;

                    if (nGAY_PHEP.TRANGTHAI == "Đã duyệt")
                    {
                        DateTime start = nGAY_PHEP.NGAY_BATDAU ?? DateTime.Now;
                        DateTime end = nGAY_PHEP.NGAY_KETTHUC ?? start;

                        for (var dt = start.Date; dt <= end.Date; dt = dt.AddDays(1))
                        {
                            var checkCC = db.CHAMCONG_TONGHOP.FirstOrDefault(c => c.MANV == nGAY_PHEP.MANV && c.NGAY == dt);
                            if (checkCC != null)
                            {
                                if (nGAY_PHEP.LOAI.Contains("Có lương") || nGAY_PHEP.LOAI.Contains("Phép"))
                                    checkCC.TRANGTHAI = "Nghỉ phép";
                                else
                                    checkCC.TRANGTHAI = "Nghỉ không lương";

                                checkCC.SOGIOCONG = 0;
                            }
                        }
                    }
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi khi cập nhật trạng thái nghỉ phép: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nGAY_PHEP.MANV);
            return View(nGAY_PHEP);
        }

        // --- PHẦN SỬA ĐỔI CHÍNH Ở ĐÂY ---

        // GET: NGAY_PHEPs/Delete/5 (Hàm này ông đang thiếu nè)
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            NGAY_PHEP nGAY_PHEP = db.NGAY_PHEP.Find(id);
            if (nGAY_PHEP == null)
            {
                return HttpNotFound();
            }
            return View(nGAY_PHEP);
        }

        // POST: NGAY_PHEPs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                NGAY_PHEP nGAY_PHEP = db.NGAY_PHEP.Find(id);
                if (nGAY_PHEP != null)
                {
                    // Logic bổ sung: Nếu đơn đã duyệt mà xóa, thì reset lại bảng chấm công
                    if (nGAY_PHEP.TRANGTHAI == "Đã duyệt")
                    {
                        DateTime start = nGAY_PHEP.NGAY_BATDAU ?? DateTime.Now;
                        DateTime end = nGAY_PHEP.NGAY_KETTHUC ?? start;

                        for (var dt = start.Date; dt <= end.Date; dt = dt.AddDays(1))
                        {
                            var checkCC = db.CHAMCONG_TONGHOP.FirstOrDefault(c => c.MANV == nGAY_PHEP.MANV && c.NGAY == dt);
                            if (checkCC != null)
                            {
                                checkCC.TRANGTHAI = "Vắng"; // Hoặc trạng thái mặc định của ông
                                checkCC.SOGIOCONG = 0;
                            }
                        }
                    }

                    db.NGAY_PHEP.Remove(nGAY_PHEP);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể xóa đơn nghỉ phép này! Lỗi: " + ex.Message;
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