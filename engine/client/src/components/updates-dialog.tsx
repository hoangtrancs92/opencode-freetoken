import { Dialog, DialogPopup, DialogTitle } from '@/components/ui/dialog'

export function UpdatesDialog({ open, onOpenChange }: { open: boolean; onOpenChange: (open: boolean) => void }) {
  return <Dialog open={open} onOpenChange={onOpenChange}>
    <DialogPopup maxWidth="max-w-md" className="p-6">
      <DialogTitle>Nova AI · Demo 1.0</DialogTitle>
      <p className="mt-3 text-sm text-muted-foreground">Standalone demo. Contact the person who shared this app for a newer package.</p>
    </DialogPopup>
  </Dialog>
}
