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
    public class KYNANGsController : Controller
    {
        private QLNSCTABCEntities db = new QLNSCTABCEntities();

        // --- HÀM KIỂM TRA QUYỀN ---
        private bool IsAdmin() => Session["Role"]?.ToString() == "Admin";

        // GET: KYNANGs
        public ActionResult Index()
        {
            try
            {
                // Cho phép tất cả xem danh mục kỹ năng
                return View(db.KYNANGs.ToList());
            }
            catch (Exception ex)
            {
                TempData["Error"] = "Lỗi khi tải danh sách kỹ năng: " + ex.Message;
                return View(new List<KYNANG>());
            }
        }

        // GET: KYNANGs/Details/5
        public ActionResult Details(string id)
        {
            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);

            KYNANG kYNANG = db.KYNANGs.Find(id);
            if (kYNANG == null) return HttpNotFound();

            return View(kYNANG);
        }

        // GET: KYNANGs/Create
        public ActionResult Create()
        {
            // CHẶN USER
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Admin mới có quyền định nghĩa kỹ năng mới!";
                return RedirectToAction("Index");
            }
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create([Bind(Include = "MAKN,TENKN")] KYNANG kYNANG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.KYNANGs.Add(kYNANG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã thêm kỹ năng [" + kYNANG.TENKN + "] vào danh mục.";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Mã kỹ năng này đã tồn tại trong hệ thống!");
                }
            }
            return View(kYNANG);
        }

        // GET: KYNANGs/Edit/5
        public ActionResult Edit(string id)
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Bạn không có quyền sửa danh mục kỹ năng!";
                return RedirectToAction("Index");
            }

            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            KYNANG kYNANG = db.KYNANGs.Find(id);
            if (kYNANG == null) return HttpNotFound();
            return View(kYNANG);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit([Bind(Include = "MAKN,TENKN")] KYNANG kYNANG)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            if (ModelState.IsValid)
            {
                try
                {
                    db.Entry(kYNANG).State = EntityState.Modified;
                    db.SaveChanges();
                    TempData["Success"] = "Đã cập nhật thông tin kỹ năng thành công.";
                    return RedirectToAction("Index");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Cập nhật thất bại: " + ex.Message);
                }
            }
            return View(kYNANG);
        }

        // GET: KYNANGs/Delete/5
        public ActionResult Delete(string id)
        {
            if (!IsAdmin())
            {
                TempData["Error"] = "Chỉ Quản trị viên mới được phép xóa kỹ năng!";
                return RedirectToAction("Index");
            }

            if (id == null) return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            KYNANG kYNANG = db.KYNANGs.Find(id);
            if (kYNANG == null) return HttpNotFound();
            return View(kYNANG);
        }

        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(string id)
        {
            if (!IsAdmin()) return new HttpStatusCodeResult(HttpStatusCode.Forbidden);

            try
            {
                KYNANG kYNANG = db.KYNANGs.Find(id);
                if (kYNANG != null)
                {
                    db.KYNANGs.Remove(kYNANG);
                    db.SaveChanges();
                    TempData["Success"] = "Đã xóa kỹ năng khỏi hệ thống.";
                }
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
               
                TempData["Error"] = "Không thể xóa kỹ năng này vì đang có dữ liệu đánh giá nhân viên liên quan!";
                return RedirectToAction("Index");
            }
        }

        protected override void Dispose(bool disposing) { if (disposing) db.Dispose(); base.Dispose(disposing); }
    }
}