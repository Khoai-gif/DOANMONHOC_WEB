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
    public class CHUCVUsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // GET: CHUCVUs
        public ActionResult Index(string searchString)
        {
            var chucvus = db.CHUCVUs.AsQueryable();

            if (!string.IsNullOrEmpty(searchString))
            {
                chucvus = chucvus.Where(s => s.TENCV.Contains(searchString));
            }

            ViewBag.CurrentFilter = searchString;

            return View(chucvus.ToList());
        }

        // GET: CHUCVUs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            CHUCVU cHUCVU = db.CHUCVUs.Find(id);
            if (cHUCVU == null)
            {
                return HttpNotFound();
            }
            return View(cHUCVU);
        }

        // GET: CHUCVUs/Create
        public ActionResult Create()
        {
            return View();
        }

        // POST: CHUCVUs/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MACV,TENCV,PHUCAP")] CHUCVU cHUCVU)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.CHUCVUs.Add(cHUCVU);
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (DbEntityValidationException dbEx)
                {
                   
                    foreach (var validationErrors in dbEx.EntityValidationErrors)
                    {
                        foreach (var validationError in validationErrors.ValidationErrors)
                        {
                            ModelState.AddModelError("", "Lỗi: " + validationError.ErrorMessage);
                        }
                    }
                }
                catch (Exception )
                {
                  
                    ModelState.AddModelError("", "Không thể tạo mới. Vui lòng kiểm tra lại mã chức vụ (có thể đã tồn tại)!");
                }
            }

            return View(cHUCVU);
        }

        // GET: CHUCVUs/Edit/5
        public ActionResult Edit(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            CHUCVU cHUCVU = db.CHUCVUs.Find(id);
            if (cHUCVU == null)
            {
                return HttpNotFound();
            }
            return View(cHUCVU);
        }

        // POST: CHUCVUs/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MACV,TENCV,PHUCAP")] CHUCVU cHUCVU)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(cHUCVU).State = EntityState.Modified;
                    db.SaveChanges();
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Cập nhật thất bại! Lỗi: " + ex.Message);
                }
            }
            return View(cHUCVU);
        }

        // GET: CHUCVUs/Delete/5
        public ActionResult Delete(string id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            CHUCVU cHUCVU = db.CHUCVUs.Find(id);
            if (cHUCVU == null)
            {
                return HttpNotFound();
            }
            return View(cHUCVU);
        }

        // POST: CHUCVUs/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            try
            {
                CHUCVU cHUCVU = db.CHUCVUs.Find(id);
                if (cHUCVU == null) return HttpNotFound();

                db.CHUCVUs.Remove(cHUCVU);
                db.SaveChanges();
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
          
                TempData["Error"] = "Không thể xóa chức vụ này vì đang có dữ liệu liên quan (nhân viên, lương...)!";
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