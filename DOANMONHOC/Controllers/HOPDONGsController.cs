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
    public class HOPDONGsController : Controller
    {
        private readonly QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: HOPDONGs
        public ActionResult Index()
        {
            var danhSach = db.V_HOPDONG_TONGHOP.ToList();
            return View(danhSach);
        }

        // GET: HOPDONGs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            var hOPDONG = db.V_HOPDONG_TONGHOP.FirstOrDefault(x => x.MAHD == id);
            if (hOPDONG == null)
            {
                return HttpNotFound();
            }
            return View(hOPDONG);
        }

        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAHD,MANV,LOAIHD,NGAYKY,NGAYHETHAN,LUONGTHOATHUAN,TRANGTHAI")] HOPDONG hOPDONG)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.HOPDONGs.Add(hOPDONG);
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
                    ModelState.AddModelError("", "Lỗi: Không thể tạo hợp đồng. Vui lòng kiểm tra lại Mã hợp đồng!");
                }
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", hOPDONG.MANV);
            return View(hOPDONG);
        }

        public ActionResult Edit(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            HOPDONG hOPDONG = db.HOPDONGs.Find(id);
            if (hOPDONG == null) return HttpNotFound();

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", hOPDONG.MANV);
            return View(hOPDONG);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAHD,MANV,LOAIHD,NGAYKY,NGAYHETHAN,LUONGTHOATHUAN,TRANGTHAI")] HOPDONG hOPDONG)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(hOPDONG).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi khi cập nhật hợp đồng: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", hOPDONG.MANV);
            return View(hOPDONG);
        }

        public ActionResult Delete(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            var hOPDONG = db.V_HOPDONG_TONGHOP.FirstOrDefault(x => x.MAHD == id);
            if (hOPDONG == null) return HttpNotFound();

            return View(hOPDONG);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                HOPDONG hOPDONG = db.HOPDONGs.Find(id);
                if (hOPDONG != null)
                {
                    db.HOPDONGs.Remove(hOPDONG);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể xóa hợp đồng này! Có thể do dữ liệu đang được sử dụng ở bảng khác.";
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