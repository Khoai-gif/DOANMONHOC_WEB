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
    public class NHANTHANsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: NHANTHANs
        public ActionResult Index(string searchString)
        {
            try
            {
                var nhanthans = db.NHANTHANs.Include(n => n.NHANVIEN);

                if (!String.IsNullOrEmpty(searchString))
                {
                    nhanthans = nhanthans.Where(s => s.HOTEN.Contains(searchString) || s.NHANVIEN.HOTEN.Contains(searchString));
                }

                ViewBag.CurrentFilter = searchString;
                ViewBag.TongNhanThan = nhanthans.Count();
                return View(nhanthans.ToList());
            }
            catch (Exception ex)
            {
                return Content("Lỗi tải danh sách thân nhân: " + ex.Message);
            }
        }

        // GET: NHANTHANs/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            NHANTHAN nHANTHAN = db.NHANTHANs.Find(id);
            if (nHANTHAN == null) return HttpNotFound();

            return View(nHANTHAN);
        }

        // GET: NHANTHANs/Create
        public ActionResult Create()
        {
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN");
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MANT,MANV,HOTEN,QUANHE,NAMSINH,SDT,DIACHI,NGHENGHIEP,GHICHU")] NHANTHAN nHANTHAN)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.NHANTHANs.Add(nHANTHAN);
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
                    ModelState.AddModelError("", "Không thể thêm thân nhân. Lỗi: " + ex.Message);
                }
            }

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nHANTHAN.MANV);
            return View(nHANTHAN);
        }

        // GET: NHANTHANs/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            NHANTHAN nHANTHAN = db.NHANTHANs.Find(id);
            if (nHANTHAN == null) return HttpNotFound();

            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nHANTHAN.MANV);
            return View(nHANTHAN);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MANT,MANV,HOTEN,QUANHE,NAMSINH,SDT,DIACHI,NGHENGHIEP,GHICHU")] NHANTHAN nHANTHAN)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(nHANTHAN).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Lỗi khi cập nhật thông tin: " + ex.Message);
                }
            }
            ViewBag.MANV = new SelectList(db.NHANVIENs, "MANV", "HOTEN", nHANTHAN.MANV);
            return View(nHANTHAN);
        }

        // GET: NHANTHANs/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            NHANTHAN nHANTHAN = db.NHANTHANs.Find(id);
            if (nHANTHAN == null) return HttpNotFound();

            return View(nHANTHAN);
        }

        // POST: NHANTHANs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            try
            {
                NHANTHAN nHANTHAN = db.NHANTHANs.Find(id);
                if (nHANTHAN != null)
                {
                    db.NHANTHANs.Remove(nHANTHAN);
                    db.SaveChanges();
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Không thể xóa thông tin thân nhân này!";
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