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
    public class DANHGIANVsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: DANHGIANVs
        public ActionResult Index()
        {
            var dANHGIANVs = db.DANHGIANVs.Include(d => d.KYNANG).Include(d => d.NHANVIEN);
            return View(dANHGIANVs.ToList());
        }

        // GET: DANHGIANVs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            DANHGIANV dANHGIANV = db.DANHGIANVs.Find(id);
            if (dANHGIANV == null)
            {
                return HttpNotFound();
            }
            return View(dANHGIANV);
        }

        // GET: DANHGIANVs/Create
        public ActionResult Create()
        {
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN");
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        // POST: DANHGIANVs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANV,MAKN,MUCDO")] DANHGIANV dANHGIANV)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.DANHGIANVs.Add(dANHGIANV);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (DbEntityValidationException dbEx)
                {
                    foreach (var validationErrors in dbEx.EntityValidationErrors)
                    {
                        foreach (var validationError in validationErrors.ValidationErrors)
                        {
                            ModelState.AddModelError("", "Lỗi dữ liệu: " + validationError.ErrorMessage);
                        }
                    }
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Không thể tạo đánh giá. Có thể bản ghi này đã tồn tại hoặc lỗi kết nối!");
                }
            }

            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", dANHGIANV.MAKN);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", dANHGIANV.MANV);
            return View(dANHGIANV);
        }

        // GET: DANHGIANVs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            DANHGIANV dANHGIANV = db.DANHGIANVs.Find(id);
            if (dANHGIANV == null)
            {
                return HttpNotFound();
            }
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", dANHGIANV.MAKN);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", dANHGIANV.MANV);
            return View(dANHGIANV);
        }

        // POST: DANHGIANVs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MANV,MAKN,MUCDO")] DANHGIANV dANHGIANV)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(dANHGIANV).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Cập nhật thất bại: " + ex.Message);
                }
            }
            ViewBag.MAKN = new SelectList(db.KYNANGs, "MAKN", "TENKN", dANHGIANV.MAKN);
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", dANHGIANV.MANV);
            return View(dANHGIANV);
        }

        // GET: DANHGIANVs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            DANHGIANV dANHGIANV = db.DANHGIANVs.Find(id);
            if (dANHGIANV == null)
            {
                return HttpNotFound();
            }
            return View(dANHGIANV);
        }

        // POST: DANHGIANVs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                DANHGIANV dANHGIANV = db.DANHGIANVs.Find(id);
                if (dANHGIANV != null)
                {
                    db.DANHGIANVs.Remove(dANHGIANV);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể xóa bản ghi đánh giá này!";
                return RedirectToAction("Index");
            }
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